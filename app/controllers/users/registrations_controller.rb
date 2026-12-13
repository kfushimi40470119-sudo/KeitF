class Users::RegistrationsController < Devise::RegistrationsController
  protected

  def update_resource(resource, params)
    if resource.provider.present?
      resource.update_without_password(params.except(:current_password, :email, :password, :password_confirmation))
    else
      super
    end
  end

  def after_update_path_for(resource)
    user_path(resource)
  end
end