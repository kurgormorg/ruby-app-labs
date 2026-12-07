class ApartmentsController < ApplicationController
  def index
    render json: Apartment.order(:id)
  end

  def show
    render json: Apartment.find(params[:id])
  end
end
