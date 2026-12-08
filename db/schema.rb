# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.2].define(version: 2026_12_08_084129) do
  create_table "action_text_rich_texts", force: :cascade do |t|
    t.string "name", null: false
    t.text "body"
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "comments", force: :cascade do |t|
    t.integer "reply_id", null: false
    t.integer "user_id", null: false
    t.string "original_locale"
    t.json "translations", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "edited_at"
    t.index ["reply_id"], name: "index_comments_on_reply_id"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "noticed_events", force: :cascade do |t|
    t.string "type"
    t.string "record_type"
    t.bigint "record_id"
    t.json "params"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "notifications_count"
    t.index ["created_at"], name: "index_noticed_events_on_created_at"
    t.index ["record_type", "record_id"], name: "index_noticed_events_on_record"
  end

  create_table "noticed_notifications", force: :cascade do |t|
    t.string "type"
    t.bigint "event_id", null: false
    t.string "recipient_type", null: false
    t.bigint "recipient_id", null: false
    t.datetime "read_at", precision: nil
    t.datetime "seen_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_noticed_notifications_on_event_id"
    t.index ["recipient_type", "recipient_id"], name: "index_noticed_notifications_on_recipient"
  end

  create_table "question_user_visits", force: :cascade do |t|
    t.integer "question_id", null: false
    t.integer "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["question_id", "user_id"], name: "index_question_user_visits_on_question_id_and_user_id", unique: true
    t.index ["user_id"], name: "index_question_user_visits_on_user_id"
  end

  create_table "questions", force: :cascade do |t|
    t.string "title", null: false
    t.date "publish_date"
    t.integer "replies_count", default: 0, null: false
    t.string "original_locale"
    t.json "translations", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "active", default: false, null: false
    t.datetime "last_reply_at"
    t.index ["publish_date"], name: "index_questions_on_publish_date", unique: true
  end

  create_table "reactions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "reactable_type", null: false
    t.integer "reactable_id", null: false
    t.string "kind", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["reactable_type", "reactable_id", "user_id", "kind"], name: "idx_on_reactable_type_reactable_id_user_id_kind_3966eca1fb", unique: true
    t.index ["user_id"], name: "index_reactions_on_user_id"
  end

  create_table "replies", force: :cascade do |t|
    t.integer "question_id", null: false
    t.integer "user_id", null: false
    t.string "original_locale"
    t.json "translations", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "comments_count", default: 0, null: false
    t.datetime "edited_at"
    t.index ["question_id", "user_id"], name: "index_replies_on_question_id_and_user_id", unique: true
    t.index ["question_id"], name: "index_replies_on_question_id"
    t.index ["user_id"], name: "index_replies_on_user_id"
  end

  create_table "reply_subscriptions", force: :cascade do |t|
    t.integer "reply_id", null: false
    t.integer "user_id", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["reply_id", "user_id"], name: "index_reply_subscriptions_on_reply_id_and_user_id", unique: true
    t.index ["user_id"], name: "index_reply_subscriptions_on_user_id"
  end

  create_table "user_follows", force: :cascade do |t|
    t.integer "follower_id", null: false
    t.integer "followee_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["followee_id"], name: "index_user_follows_on_followee_id"
    t.index ["follower_id", "followee_id"], name: "index_user_follows_on_follower_id_and_followee_id", unique: true
  end

  create_table "user_oauth_providers", force: :cascade do |t|
    t.string "provider", null: false
    t.string "uid", null: false
    t.integer "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["provider", "uid"], name: "index_user_oauth_providers_on_provider_and_uid", unique: true
    t.index ["user_id", "provider"], name: "index_user_oauth_providers_on_user_id_and_provider", unique: true
    t.index ["user_id"], name: "index_user_oauth_providers_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "ui_settings", default: {}, null: false
    t.string "auth_token"
    t.boolean "admin", default: false, null: false
    t.integer "notification_bits", default: 0, null: false
    t.string "nickname", null: false
    t.index ["auth_token"], name: "index_users_on_auth_token", unique: true, where: "auth_token IS NOT NULL"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["nickname"], name: "index_users_on_nickname", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "comments", "replies"
  add_foreign_key "comments", "users"
  add_foreign_key "question_user_visits", "questions"
  add_foreign_key "question_user_visits", "users"
  add_foreign_key "reactions", "users"
  add_foreign_key "replies", "questions"
  add_foreign_key "replies", "users"
  add_foreign_key "reply_subscriptions", "replies"
  add_foreign_key "reply_subscriptions", "users"
  add_foreign_key "user_follows", "users", column: "followee_id"
  add_foreign_key "user_follows", "users", column: "follower_id"
  add_foreign_key "user_oauth_providers", "users"
end
