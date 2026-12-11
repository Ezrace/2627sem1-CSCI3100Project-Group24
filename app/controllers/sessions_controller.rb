class SessionsController < ApplicationController
  def new
  end

  def create
    email = params[:email].to_s.strip.downcase
    user = User.find_by(email: email)

    if user&.authenticate(params[:password].to_s)
      reset_session
      session[:user_id] = user.id

      redirect_to dashboard_path,
                  notice: "Logged in successfully."
    else
      flash.now[:alert] = "Invalid email or password."

      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session

    redirect_to root_path,
                notice: "Logged out successfully.",
                status: :see_other
  end
end
