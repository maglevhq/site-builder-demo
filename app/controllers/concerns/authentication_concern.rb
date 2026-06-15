module AuthenticationConcern
  extend ActiveSupport::Concern

  included do
    helper_method :current_user, :impersonating?, :impersonator, :impersonator?

    rescue_from Maglev::Errors::NotAuthorized do |exception|
      redirect_to main_app.new_session_path
    end
  end

  private

  def verify_user_authorization
    redirect_to new_session_path if current_user.nil?
  end

  def verify_impersonator_authorization
    redirect_to sites_path unless impersonator?
  end

  def current_user
    if session[:impersonated_user_id].present?
      @current_user ||= User.find_by(id: session[:impersonated_user_id])
    else
      @current_user ||= session[:user_id] && User.find_by(id: session[:user_id])
    end
  end

  def impersonating?
    session[:impersonated_user_id].present?
  end

  def impersonator
    @impersonator ||= User.find_by(id: session[:user_id])
  end

  def impersonator?
    session[:user_id].to_s == ENV['IMPERSONATOR_USER_ID'].to_s
  end
end