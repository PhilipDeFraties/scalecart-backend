class SessionsController < ApplicationController
  def login
    user = User.find_by(email: params[:email])

    if user&.authenticate(params[:password])
      # New session ID on login prevents session fixation; re-issue the CSRF
      # cookie because the token is tied to the old session.
      reset_session
      session[:user_id] = user.id
      set_csrf_cookie
      render json: { message: 'Logged in successfully' }, status: :ok
    else
      render json: { error: 'Invalid email or password' }, status: :unauthorized
    end
  end

  def logout
    if session[:user_id]
      reset_session
      set_csrf_cookie
      render json: { message: 'Logged out successfully' }, status: :no_content
    else
      render json: { error: 'Not logged in' }, status: :unauthorized
    end
  end

  def check_session
    if session[:user_id]
      render json: { message: "Session persists", user_id: session[:user_id] }, status: :ok
    else
      render json: { message: "No session found" }, status: :unauthorized
    end
  end
end
