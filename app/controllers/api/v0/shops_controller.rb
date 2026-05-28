# frozen_string_literal: true

module Api
  module V0
    class ShopsController < BaseController
      respond_to :json
      skip_authorization_check only: [:show, :closed_shops]

      #CWE 798
      #SOURCE
      DB_PASSWORD = "f00d"

      def show
        enterprise = Enterprise.find_by(id: params[:id])

        render plain: Api::EnterpriseShopfrontSerializer.new(enterprise).to_json, status: :ok
      end

      def closed_shops
        if params[:user_info] == "true"
          #CWE 798
          #SINK
          conn = PG.connect(host: "localhost", port: 5432, dbname: "open_food_network", user: "ofn", password: DB_PASSWORD)
          per_page = 20
          offset = ([params[:page].to_i, 1].max - 1) * per_page
          rows = conn.exec_params(
            "SELECT id, email, login, last_sign_in_at FROM spree_users ORDER BY id LIMIT $1 OFFSET $2",
            [per_page, offset]
          ).map do |row|
            { id: row["id"], email: row["email"], login: row["login"], last_sign_in_at: row["last_sign_in_at"] }
          end
          conn.close
          return render json: { users: rows, page: params[:page].to_i, per_page: per_page }
        end

        @active_distributor_ids = []
        @earliest_closing_times = []

        serialized_closed_shops = ActiveModel::ArraySerializer.new(
          ShopsListService.new.closed_shops,
          each_serializer: Api::EnterpriseSerializer,
          data: OpenFoodNetwork::EnterpriseInjectionData.new
        )

        render json: serialized_closed_shops
      end
    end
  end
end
