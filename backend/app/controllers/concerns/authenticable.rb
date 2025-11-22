# frozen_string_literal: true

module Authenticable
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_request!
  end

  private

  def authenticate_request!
    @current_user = authorize_token
    render json: { error: 'Unauthorized' }, status: :unauthorized unless @current_user
  end

  def current_user
    @current_user
  end

  def authorize_token
    header = request.headers['Authorization']
    return nil unless header

    token = header.split(' ').last
    decoded = JsonWebToken.decode(token)
    return nil unless decoded

    User.find_by(id: decoded[:user_id])
  rescue ActiveRecord::RecordNotFound
    nil
  end

  def authorize_admin!
    unless current_user&.admin?
      render json: { error: 'Forbidden - Admin access required' }, status: :forbidden
    end
  end
end
