class DashboardController < ApplicationController
  def index
    @greeting = Greeting.new
    @greetings = Greeting.all.order(created_at: :desc)
  end

  def create
    @greeting = Greeting.new(greeting_params)
    if @greeting.save
      redirect_to dashboard_path, notice: "Greeting created!"
    else
      @greetings = Greeting.all.order(created_at: :desc)
      render :index, status: :unprocessable_entity
    end
  end

  private

  def greeting_params
    params.require(:greeting).permit(:message)
  end
end
