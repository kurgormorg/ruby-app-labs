class ResortsController < ApplicationController
  def index
    render json: Resort.order(:id)
  end

  def show
    render json: Resort.find(params[:id])
  end
end
