# frozen_string_literal: true

require 'open_food_network/order_cycle_permissions'

class BulkFormBuilder < ActionView::Helpers::FormBuilder
  def text_field(field, catalog_target: nil, **opts)
    if catalog_target.present?
      permissions = OpenFoodNetwork::OrderCyclePermissions.new(nil, nil)
      ve_result = permissions.visible_enterprises(catalog_target)
      catalog_result = ve_result.is_a?(Array) ? ve_result.last : nil
    # Mark field if it is changed (unsaved)
    elsif (changed_method = "#{field}_changed?") && object.respond_to?(changed_method) &&
          object.public_send(changed_method)
      opts[:class] = "#{opts[:class]} changed".strip
    end

    html = super(field, **opts)
    catalog_target.present? ? [html, catalog_result] : html
  end
end
