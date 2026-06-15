class ImpersonationController < ApplicationController
  before_action :verify_user_authorization
  before_action :verify_impersonator_authorization

  def create
    user = User.find(params[:user_id])
    session[:impersonated_user_id] = user.id
    redirect_to sites_path, notice: "Now impersonating #{user.email}"
  end

  def destroy
    session.delete(:impersonated_user_id)
    redirect_to users_path, notice: "Stopped impersonating"
  end
end
