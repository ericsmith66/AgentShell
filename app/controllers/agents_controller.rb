class AgentsController < ApplicationController
  def new
    @agent = Agent.new
  end

  def create
    @agent = Agent.new(agent_params)
    if @agent.save
      redirect_to agents_path, notice: "Agent created!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def agent_params
    params.require(:agent).permit(:name, :description)
  end
end
