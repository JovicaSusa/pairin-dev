# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController
  # Set after an under-age attempt. It only covers this browser, so it's a
  # deterrent against retrying with another date, not enforcement.
  AGE_RESTRICTION_COOKIE = :age_restricted

  # Before Devise's own check, which would bounce them with "already signed in".
  prepend_before_action :start_search_if_signed_in, only: [:new]
  before_action :configure_sign_up_params, only: [:create]
  before_action :show_age_restriction, only: [:new, :create], if: :age_restricted?
  before_action :remember_signup_ref, only: [:new]
  # before_action :configure_account_update_params, only: [:update]

  # Where the visitor came from, like blog-<slug> from a blog prompt. Only
  # simple values, so it's safe to keep and send on.
  SIGNUP_REF = /\A[a-z0-9-]{1,80}\z/

  # GET /resource/sign_up
  # def new
  #   super
  # end

  # POST /resource
  def create
    if params[:bot_trap].present?
      return redirect_to root_path
    end

    # Under the minimum age: no account, nothing stored, and no retrying
    # with a different date for about a day. Checks the date the model would
    # store, so every format it accepts is covered.
    if User.new(sign_up_params).under_age?
      cookies.signed[AGE_RESTRICTION_COOKIE] = { value: true, expires: 24.hours, httponly: true }
      return redirect_to new_user_registration_path
    end

    super
    return unless resource.persisted?

    track_event("signed_up", { ref: session.delete(:signup_ref) }, user: resource)

    # Someone who can't apply to it, such as a 17-year-old, isn't sent back to its form.
    session.delete("user_return_to") if session.delete(:shared_search_token) && resource.signup_pair_request.nil?
  end

  # GET /resource/edit
  # def edit
  #   super
  # end

  # PUT /resource
  # def update
  #   super
  # end

  # DELETE /resource
  # def destroy
  #   super
  # end

  # GET /resource/cancel
  # Forces the session data which is usually expired after sign
  # in to be expired now. This is useful if the user wants to
  # cancel oauth signing in/up in the middle of the process,
  # removing all OAuth session data.
  # def cancel
  #   super
  # end

  # protected

  # If you have extra params to permit, append them to the sanitizer.
  # Set on the server from the session, so it can't be sent in the form.
  def build_resource(hash = {})
    super
    token = session[:shared_search_token]
    return unless action_name == "create" && token.present?

    search = PairRequest.find_by(share_token: token)
    resource.signup_pair_request = search if search && resource.same_age_group?(search.user)
  end

  def configure_sign_up_params
    devise_parameter_sanitizer.permit(:sign_up, keys: [:timezone, :date_of_birth])
  end

  def age_restricted?
    cookies.signed[AGE_RESTRICTION_COOKIE].present?
  end

  def show_age_restriction
    request.post? ? redirect_to(new_user_registration_path) : render(:age_restricted)
  end

  def remember_signup_ref
    session[:signup_ref] = params[:ref] if signup_ref
  end

  # A "find a partner" link (a blog post's closing line, a kind page) that a
  # signed-in reader follows: they want to post a search, not a sign-up page.
  def start_search_if_signed_in
    redirect_to new_users_pair_request_path(ref: signup_ref) if user_signed_in? && signup_ref
  end

  def signup_ref
    params[:ref] if params[:ref].is_a?(String) && params[:ref].match?(SIGNUP_REF)
  end

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_account_update_params
  #   devise_parameter_sanitizer.permit(:account_update, keys: [:attribute])
  # end

  # The path used after sign up.
  # def after_sign_up_path_for(resource)
  #   super(resource)
  # end

  # The path used after sign up for inactive accounts.
  # def after_inactive_sign_up_path_for(resource)
  #   super(resource)
  # end
end
