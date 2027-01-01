# Pages only admins can open (users.admin, set from the console). For anyone
# else they don't exist.
class Admin::BaseController < ApplicationController
  include Authenticated

  before_action :require_admin

  private

  def require_admin
    raise ActiveRecord::RecordNotFound unless current_user.admin?
  end
end
