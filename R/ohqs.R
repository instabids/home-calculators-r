# Zero-dependency offline validators and RFC 0001 conditional branching evaluator for
# Open Home Quote Standard (OHQS) v1.10.0 bilingual forms, 5-module packs, and municipal overlays.

.OHQS_ANSWER_TYPES <- c("single_select", "multi_select", "number", "text", "boolean", "date")
.OHQS_WHEN_OPS <- c("equals", "in", "not_in")
.OHQS_OFFICIAL_HOSTS <- c(
  "flrules.org",
  "www.davenportiowa.com",
  "www.houstonpermittingcenter.org",
  "dallascityhall.com",
  "www.denvergov.org"
)

.is_blank <- function(x) {
  !is.character(x) || length(x) != 1L || is.na(x) || !nzchar(trimws(x))
}

.is_iso_date <- function(x) {
  is.character(x) && length(x) == 1L && !is.na(x) &&
    grepl("^[0-9]{4}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$", x)
}

.has_dollar_price <- function(x) {
  is.character(x) && length(x) == 1L && !is.na(x) && grepl("\\$[0-9]", x)
}

.is_official_url <- function(u) {
  if (.is_blank(u) || !startsWith(u, "https://")) return(FALSE)
  rest <- sub("^https://", "", u)
  host <- tolower(sub("/.*$", "", rest))
  if (!nzchar(host)) return(FALSE)
  endsWith(host, ".gov") || endsWith(host, ".fl.us") || endsWith(host, ".us") ||
    (host %in% .OHQS_OFFICIAL_HOSTS)
}

.add_issue <- function(issues, path, message) {
  c(issues, list(list(path = path, message = message)))
}

.check_localized <- function(issues, obj, path) {
  if (!is.list(obj)) {
    return(.add_issue(issues, path, "Bilingual list with en and es strings is required"))
  }
  if (.is_blank(obj$en)) issues <- .add_issue(issues, paste0(path, ".en"), "English text is required")
  if (.is_blank(obj$es)) issues <- .add_issue(issues, paste0(path, ".es"), "Spanish text is required")
  if (.has_dollar_price(obj$en) || .has_dollar_price(obj$es)) {
    issues <- .add_issue(issues, path, "Dollar price figures are disallowed in OHQS scope text")
  }
  issues
}

.eval_when <- function(rule, answers) {
  if (!is.list(rule) || .is_blank(rule$question_id) || !is.list(answers)) return(FALSE)
  ans <- answers[[rule$question_id]]
  if (is.null(ans)) return(FALSE)
  vals <- as.character(rule$values)
  op <- as.character(rule$op)[1L]
  if (identical(op, "equals")) return(length(vals) >= 1L && identical(as.character(ans)[1L], vals[1L]))
  if (identical(op, "in")) return(as.character(ans)[1L] %in% vals)
  if (identical(op, "not_in")) return(!(as.character(ans)[1L] %in% vals))
  FALSE
}

ohqs_visible_questions <- function(form, answers = list()) {
  if (!is.list(form) || !is.list(form$questions)) {
    stop("form must be a list containing a questions list", call. = FALSE)
  }
  out <- list()
  for (q in form$questions) {
    if (is.null(q$when) || .eval_when(q$when, answers)) {
      out[[length(out) + 1L]] <- q
    }
  }
  out
}

ohqs_validate_form <- function(form) {
  issues <- list()
  if (!is.list(form)) {
    return(list(valid = FALSE, issues = list(list(path = "$", message = "form must be a list"))))
  }
  if (!identical(form$schema_version, "1.0.0")) {
    issues <- .add_issue(issues, "schema_version", "Expected OHQS form schema_version 1.0.0")
  }
  if (.is_blank(form$form_id)) issues <- .add_issue(issues, "form_id", "form_id is required")
  if (!identical(form$license, "CC-BY-4.0")) {
    issues <- .add_issue(issues, "license", "OHQS form license must be CC-BY-4.0")
  }
  if (!.is_iso_date(form$updated_on)) {
    issues <- .add_issue(issues, "updated_on", "updated_on must use YYYY-MM-DD format")
  }
  if (!is.list(form$trade)) {
    issues <- .add_issue(issues, "trade", "trade list is required")
  } else {
    if (.is_blank(form$trade$slug)) issues <- .add_issue(issues, "trade.slug", "trade.slug is required")
    if (.is_blank(form$trade$category)) issues <- .add_issue(issues, "trade.category", "trade.category is required")
    issues <- .check_localized(issues, form$trade$label, "trade.label")
  }
  issues <- .check_localized(issues, form$title, "title")

  qs <- form$questions
  if (!is.list(qs) || length(qs) == 0L) {
    issues <- .add_issue(issues, "questions", "At least one question is required")
    return(list(valid = length(issues) == 0L, issues = issues))
  }

  seen_ids <- character(0)
  prev_order <- -1L
  for (i in seq_along(qs)) {
    q <- qs[[i]]
    qpath <- sprintf("questions[%d]", i)
    if (.is_blank(q$id)) {
      issues <- .add_issue(issues, paste0(qpath, ".id"), "Question id is required")
    } else if (q$id %in% seen_ids) {
      issues <- .add_issue(issues, paste0(qpath, ".id"), paste("Duplicate question id:", q$id))
    }
    ord <- suppressWarnings(as.integer(q$order))
    if (length(ord) != 1L || is.na(ord) || ord <= prev_order) {
      issues <- .add_issue(issues, paste0(qpath, ".order"), "Question order must be strictly ascending")
    } else {
      prev_order <- ord
    }
    if (.is_blank(q$answer_type) || !(q$answer_type %in% .OHQS_ANSWER_TYPES)) {
      issues <- .add_issue(issues, paste0(qpath, ".answer_type"), "Unsupported answer_type")
    }
    issues <- .check_localized(issues, q$prompt, paste0(qpath, ".prompt"))

    opts <- q$options
    if (!is.null(q$answer_type) && q$answer_type %in% c("single_select", "multi_select")) {
      if (!is.list(opts) || length(opts) == 0L) {
        issues <- .add_issue(issues, paste0(qpath, ".options"), "Select questions require at least one option")
      }
    }
    if (is.list(opts) && length(opts) > 0L) {
      for (j in seq_along(opts)) {
        if (.is_blank(opts[[j]]$value)) {
          issues <- .add_issue(issues, sprintf("%s.options[%d].value", qpath, j), "Option value is required")
        }
        issues <- .check_localized(issues, opts[[j]]$label, sprintf("%s.options[%d].label", qpath, j))
      }
    }
    if (!is.null(q$when)) {
      if (!is.list(q$when) || .is_blank(q$when$question_id) || !(q$when$question_id %in% seen_ids)) {
        issues <- .add_issue(
          issues,
          paste0(qpath, ".when.question_id"),
          "RFC 0001 violation: when.question_id must reference an earlier question"
        )
      }
      if (!is.list(q$when) || .is_blank(q$when$op) || !(q$when$op %in% .OHQS_WHEN_OPS)) {
        issues <- .add_issue(issues, paste0(qpath, ".when.op"), "Unsupported when operator")
      }
      if (!is.list(q$when) || length(q$when$values) == 0L) {
        issues <- .add_issue(issues, paste0(qpath, ".when.values"), "when.values must be non-empty")
      }
    }
    if (!.is_blank(q$id)) seen_ids <- c(seen_ids, q$id)
  }

  list(valid = length(issues) == 0L, issues = issues)
}

ohqs_validate_five_module_pack <- function(pack) {
  issues <- list()
  if (!is.list(pack)) {
    return(list(valid = FALSE, issues = list(list(path = "$", message = "pack must be a list"))))
  }
  if (!identical(pack$schema_version, "1.0.0")) {
    issues <- .add_issue(issues, "schema_version", "Expected OHQS 5-module pack schema_version 1.0.0")
  }
  if (.is_blank(pack$trade_slug)) issues <- .add_issue(issues, "trade_slug", "trade_slug is required")
  if (!identical(pack$license, "CC-BY-4.0")) issues <- .add_issue(issues, "license", "Pack license must be CC-BY-4.0")
  if (!.is_iso_date(pack$updated_on)) issues <- .add_issue(issues, "updated_on", "updated_on must use YYYY-MM-DD format")

  if (!is.list(pack$scope_items) || length(pack$scope_items) == 0L) {
    issues <- .add_issue(issues, "scope_items", "Module 1 (scope_items) must be non-empty")
  } else {
    for (i in seq_along(pack$scope_items)) {
      if (.is_blank(pack$scope_items[[i]]$id)) {
        issues <- .add_issue(issues, sprintf("scope_items[%d].id", i), "Scope item id is required")
      }
      issues <- .check_localized(issues, pack$scope_items[[i]]$label, sprintf("scope_items[%d].label", i))
    }
  }
  if (!is.list(pack$site_measurements) || length(pack$site_measurements) == 0L) {
    issues <- .add_issue(issues, "site_measurements", "Module 2 (site_measurements) must be non-empty")
  } else {
    for (i in seq_along(pack$site_measurements)) {
      if (.is_blank(pack$site_measurements[[i]]$unit)) {
        issues <- .add_issue(issues, sprintf("site_measurements[%d].unit", i), "Measurement unit is required")
      }
      issues <- .check_localized(issues, pack$site_measurements[[i]]$label, sprintf("site_measurements[%d].label", i))
    }
  }
  if (!is.list(pack$exclusions) || length(pack$exclusions) == 0L) {
    issues <- .add_issue(issues, "exclusions", "Module 3 (exclusions) must be non-empty")
  } else {
    for (i in seq_along(pack$exclusions)) {
      issues <- .check_localized(issues, pack$exclusions[[i]]$label, sprintf("exclusions[%d].label", i))
    }
  }
  if (length(pack$permit_triggers) == 0L) {
    issues <- .add_issue(issues, "permit_triggers", "Module 4 (permit_triggers) must be non-empty")
  } else {
    for (i in seq_along(pack$permit_triggers)) {
      txt <- as.character(pack$permit_triggers[[i]])
      if (.is_blank(txt) || .has_dollar_price(txt)) {
        issues <- .add_issue(issues, sprintf("permit_triggers[%d]", i), "Invalid permit trigger text")
      }
    }
  }
  if (length(pack$homeowner_decisions) == 0L) {
    issues <- .add_issue(issues, "homeowner_decisions", "Module 5 (homeowner_decisions) must be non-empty")
  } else {
    for (i in seq_along(pack$homeowner_decisions)) {
      txt <- as.character(pack$homeowner_decisions[[i]])
      if (.is_blank(txt) || .has_dollar_price(txt)) {
        issues <- .add_issue(issues, sprintf("homeowner_decisions[%d]", i), "Invalid homeowner decision text")
      }
    }
  }

  list(valid = length(issues) == 0L, issues = issues)
}

ohqs_validate_city_overlay <- function(overlay) {
  issues <- list()
  if (!is.list(overlay)) {
    return(list(valid = FALSE, issues = list(list(path = "$", message = "overlay must be a list"))))
  }
  if (!identical(overlay$schema_version, "1.0.0")) {
    issues <- .add_issue(issues, "schema_version", "Expected OHQS city overlay schema_version 1.0.0")
  }
  if (.is_blank(overlay$overlay_id)) issues <- .add_issue(issues, "overlay_id", "overlay_id is required")
  if (.is_blank(overlay$city)) issues <- .add_issue(issues, "city", "city is required")
  if (.is_blank(overlay$state) || !grepl("^[A-Z]{2}$", overlay$state)) {
    issues <- .add_issue(issues, "state", "state must be a 2-letter uppercase US postal code")
  }
  if (.is_blank(overlay$trade_slug)) issues <- .add_issue(issues, "trade_slug", "trade_slug is required")
  if (.is_blank(overlay$status) || overlay$status %in% c("draft", "in_audit")) {
    issues <- .add_issue(issues, "status", "City overlay status must be published/live, not draft or in_audit")
  }
  if (!identical(overlay$license, "CC-BY-4.0")) {
    issues <- .add_issue(issues, "license", "City overlay license must be CC-BY-4.0")
  }
  if (!.is_iso_date(overlay$retrieved_on)) {
    issues <- .add_issue(issues, "retrieved_on", "retrieved_on must use YYYY-MM-DD format")
  }
  if (.is_blank(overlay$disclaimer) || !grepl("not legal advice", tolower(overlay$disclaimer), fixed = TRUE)) {
    issues <- .add_issue(issues, "disclaimer", "City overlay disclaimer must include 'not legal advice'")
  } else if (.has_dollar_price(overlay$disclaimer)) {
    issues <- .add_issue(issues, "disclaimer", "Dollar price figures are disallowed in overlay disclaimer")
  }
  urls <- as.character(overlay$source_urls)
  if (length(urls) == 0L) {
    issues <- .add_issue(issues, "source_urls", "At least one official public-record URL is required")
  } else {
    for (i in seq_along(urls)) {
      if (!.is_official_url(urls[i])) {
        issues <- .add_issue(issues, sprintf("source_urls[%d]", i), "Source URL must use https:// on an official municipal/government host")
      }
    }
  }
  quotes <- overlay$verbatim_quotes
  if (!is.list(quotes) || length(quotes) == 0L) {
    issues <- .add_issue(issues, "verbatim_quotes", "At least one verbatim public-record excerpt is required")
  } else {
    for (i in seq_along(quotes)) {
      if (!.is_official_url(quotes[[i]]$source_url)) {
        issues <- .add_issue(issues, sprintf("verbatim_quotes[%d].source_url", i), "Quote source_url must be an official https:// municipal/government host")
      }
      if (.is_blank(quotes[[i]]$excerpt) || .has_dollar_price(quotes[[i]]$excerpt)) {
        issues <- .add_issue(issues, sprintf("verbatim_quotes[%d].excerpt", i), "Quote excerpt must be non-empty and contain no dollar price figures")
      }
    }
  }

  list(valid = length(issues) == 0L, issues = issues)
}
