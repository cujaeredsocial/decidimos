# frozen_string_literal: true

# Shows the app version at the bottom of every admin page through the
# layout's `snippets.display(:foot)` hook, so the Decidim admin layout is not
# overridden. Same pattern as Decidim::Dev::NeedsDevelopmentTools.
Rails.application.config.to_prepare do
  Decidim::Admin::ApplicationController.class_eval do
    before_action :add_app_version_footer

    private

    def add_app_version_footer
      return unless request.format.html?

      snippets.add(:foot, helpers.render(partial: "decidim_cujae/app_version",
                                         locals: { css_class: "text-center text-gray-2 py-2" }))
    end
  end
end
