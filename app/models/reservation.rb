class Reservation < ApplicationRecord
  belongs_to :user
  belongs_to :room

  validates :checkin_at, presence: true
  validates :checkout_at, presence: true
  validates :guest_count, presence: true

  # カスタムバリデーション
  validate :checkin_not_in_past
  validate :checkout_after_checkin
  validate :guest_count_at_least_one
  validate :no_overlapping_reservations

  # 宿泊日数を計算するメソッド
  def stay_days
    return 0 if checkin_at.blank? || checkout_at.blank?

    (checkout_at - checkin_at).to_i
  end

  # 合計金額を計算するメソッド（日数 × 1泊料金 × 人数）
  def total_price
    return 0 if room.blank? || guest_count.blank?

    stay_days * room.price * guest_count
  end

  private

  # 1. チェックイン >= 本日
  def checkin_not_in_past
    return if checkin_at.blank?

    if checkin_at < Date.current
      errors.add(:checkin_at, "は本日以降の日付を選択してください")
    end
  end

  # 2. チェックアウト > チェックイン
  def checkout_after_checkin
    return if checkout_at.blank? || checkin_at.blank?

    if checkout_at <= checkin_at
      errors.add(:checkout_at, "はチェックイン日より後の日付を選択してください")
    end
  end

  # 3. 人数 >= 1
  def guest_count_at_least_one
    return if guest_count.blank?

    if guest_count.to_i < 1
      errors.add(:guest_count, "は1名以上で入力してください")
    end
  end

  # 4. 重複予約のチェック
  def no_overlapping_reservations
    return if checkin_at.blank? || checkout_at.blank?

    overlapping = Reservation.where(room_id: room_id)
                             .where.not(id: id)
                             .where("checkin_at < ? AND checkout_at > ?", checkout_at, checkin_at)
    if overlapping.exists?
      errors.add(:base, "選択された期間はすでに予約が入っています")
    end
  end
end
