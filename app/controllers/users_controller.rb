class UsersController < ApplicationController
  before_action :verify_user_authorization, only: [:index]
  before_action :verify_impersonator_authorization, only: [:index]

  layout :resolve_layout

  # GET /users (admin only)
  def index
    scope = User.where.not(id: current_user.id).order(:email)
    scope = scope.where('email ILIKE ?', "%#{params[:q]}%") if params[:q].present?
    @pagy, @users = pagy(scope)
  end

  # GET /users/new
  def new
    redirect_to sites_path if current_user

    @user = User.new
  end

  # POST /users or /users.json
  def create
    @user = User.new(user_params)

    respond_to do |format|
      if @user.save
        session[:user_id] = @user.id
        format.html { redirect_to sites_path, notice: "Your account was successfully created." }
        format.json { render :show, status: :created, location: @user }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  private

  def resolve_layout
    action_name == 'index' ? 'application' : 'authentication'
  end

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation)
  end
end
