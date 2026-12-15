module ApplicationHelper
  def field_error(model, attribute)
    return unless model && model.errors[attribute].any?

    content_tag(:p, model.errors.full_messages_for(attribute).first, class: "field-error-text")
  end
end
