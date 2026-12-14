require 'rails_helper'

RSpec.describe 'CSRF protection', type: :request do
  let(:user) { create(:user, password: 'password123') }
  let(:credentials) { { email: user.email, password: 'password123' } }

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
    example.run
  ensure
    ActionController::Base.allow_forgery_protection = original
  end

  def csrf_token
    CGI.unescape(cookies['CSRF-TOKEN'])
  end

  it 'rejects a login without a CSRF token' do
    post '/login', params: credentials

    expect(response).to have_http_status(422)
    get '/check_session'
    expect(response).to have_http_status(:unauthorized)
  end

  it 'accepts a login with the token from the CSRF cookie' do
    get '/check_session'
    post '/login', params: credentials, headers: { 'X-CSRF-Token' => csrf_token }

    expect(response).to have_http_status(:ok)
  end

  it 'issues a new session and a working CSRF token on login' do
    get '/check_session'
    old_token = csrf_token
    post '/login', params: credentials, headers: { 'X-CSRF-Token' => old_token }

    expect(csrf_token).not_to eq(old_token)

    delete '/logout', headers: { 'X-CSRF-Token' => csrf_token }
    expect(response).to have_http_status(:no_content)
  end
end
