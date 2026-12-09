module SearchHelper
  # Finds matching snippets in title and description for the given keyword
  # Returns a hash with :title_matches and :description_matches arrays
  def search_matches(item, keyword)
    return { title_matches: [], description_matches: [] } if keyword.blank?

    sanitized = keyword.strip.downcase
    pattern = Regexp.new(Regexp.escape(sanitized), Regexp::IGNORECASE)

    title_matches = item.title.to_s.scan(pattern).uniq
    description_matches = item.description.to_s.scan(pattern).uniq

    {
      title_matches: title_matches,
      description_matches: description_matches
    }
  end

  # Returns a match hint for the item row.
  # - If the keyword matches the title, return "" (nothing shown).
  # - If the keyword matches only the description, return "description MATCHED".
  def search_match_snippet(item, keyword)
    return "" if keyword.blank?

    matches = search_matches(item, keyword)

    return "" if matches[:title_matches].any?

    return "MATCHED in description" if matches[:description_matches].any?

    ""
  end

  # Highlights the keyword in text with HTML <mark> tags
  def highlight_keyword(text, keyword)
    return text if keyword.blank?

    sanitized = keyword.strip
    pattern = Regexp.new(Regexp.escape(sanitized), Regexp::IGNORECASE)

    text.to_s.gsub(pattern) { |match| "<mark>#{match}</mark>" }.html_safe
  end
end
