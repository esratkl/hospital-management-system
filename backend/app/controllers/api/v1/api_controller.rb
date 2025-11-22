module Api
  module V1
    class ApiController < ApplicationController
      # authenticate_request! is defined in Authenticable concern
      
      rescue_from ActiveRecord::RecordNotFound, with: :not_found

      private

      def not_found
        render json: { error: 'Not found' }, status: :not_found
      end
    end
  end
end
