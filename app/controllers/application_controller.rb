class ApplicationController < ActionController::Base
  include AuthenticationConcern
  include HoneybadgerContextConcern
  include Pagy::Backend

  helper Ncuikit::ApplicationHelper
end
