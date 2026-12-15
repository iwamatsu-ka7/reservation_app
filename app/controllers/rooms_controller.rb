class RoomsController < ApplicationController
  before_action :authenticate_user!, only: [ :new, :create, :index, :edit, :update, :destroy ]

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
      redirect_to @room, notice: "施設が作成されました。"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @room = Room.find(params[:id])
    @reservation = Reservation.new
  end

  def edit
    @room = current_user.rooms.find(params[:id])
  end

  def update
    @room = current_user.rooms.find(params[:id])
    if @room.update(room_params)
      redirect_to @room, notice: "施設情報を更新しました。"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @room = current_user.rooms.find(params[:id])
    @room.destroy
    redirect_to rooms_path, notice: "施設を削除しました。", status: :see_other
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
