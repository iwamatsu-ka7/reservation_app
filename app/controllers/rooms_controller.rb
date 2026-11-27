class RoomsController < ApplicationController
  before_action :authenticate_user!, only: [:new, :create, :index]

  def index
    # 必須要件：施設一覧は自分が作成した施設のみ
    @rooms = current_user.rooms.order(created_at: :desc)
  end

  def new
    @room = Room.new
  end

  def create
    @room = current_user.rooms.build(room_params)
    if @room.save
      redirect_to @room, notice: "施設を登録しました"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @room = Room.find(params[:id])
  end

    def search
    @rooms = Room.all

    # エリア検索（住所を対象にあいまい検索）
    if params[:area].present?
      @rooms = @rooms.where("address LIKE ?", "%#{params[:area]}%")
    end

    # フリーワード検索（施設名・詳細を対象にあいまい検索）
    if params[:keyword].present?
      @rooms = @rooms.where("name LIKE ? OR description LIKE ?", "%#{params[:keyword]}%", "%#{params[:keyword]}%")
    end
  end

  private

  def room_params
    params.require(:room).permit(:name, :description, :price, :address, :image)
  end
end

