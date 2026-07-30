class FixExpensesReplacePayerNameWithDate < ActiveRecord::Migration[7.2]
  def up
    # Step 1: Add date as nullable so existing rows aren't rejected by MySQL strict mode
    add_column :expenses, :date, :date, null: true, after: :amount

    # Step 2: Backfill existing rows using created_at as the best available proxy
    execute("UPDATE expenses SET date = DATE(created_at) WHERE date IS NULL")

    # Step 3: Now that all rows have a value, enforce NOT NULL
    change_column_null :expenses, :date, false

    # Step 4: Drop the old payer_name column
    remove_column :expenses, :payer_name, if_exists: true
  end

  def down
    add_column :expenses, :payer_name, :string, limit: 100, null: false, default: "Unknown", after: :category_id
    change_column_default :expenses, :payer_name, nil
    remove_column :expenses, :date
  end
end
