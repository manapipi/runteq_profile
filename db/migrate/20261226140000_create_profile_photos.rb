class CreateProfilePhotos < ActiveRecord::Migration[8.1]
  def up
    # 写真の中身は大きいので、プロフとは別の表にしまう
    create_table :profile_photos do |t|
      t.references :profile, null: false, foreign_key: true, index: { unique: true }
      t.binary :data, null: false

      t.timestamps
    end

    # 写真があるかどうかと、いつ変えたかだけを、プロフのほうに持つ
    add_column :profiles, :photo_updated_at, :datetime

    # 使わなくなった、前の写真の表を消す
    drop_table :active_storage_variant_records
    drop_table :active_storage_attachments
    drop_table :active_storage_blobs
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
