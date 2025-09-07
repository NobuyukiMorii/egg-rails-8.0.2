class CreateMasterColors < ActiveRecord::Migration[8.0]
  def up
    create_table Master::Color.table_name do |t|
      t.string :name,      null: false
      t.string :name_key,  null: false
      t.string :color_code, null: false
      t.timestamps
      t.datetime "deleted_at"
    end

    add_data
  end

  def down
    drop_table Master::Color.table_name
  end

  private

  def add_data
    require "nokogiri"
    require "active_support/core_ext/string/inflections"

    local_path = Rails.root.join("db/data/htmcolor.htm")
    unless File.exist?(local_path)
      raise <<~MSG
        db/data/htmcolor.htm not found.
        Save https://www.computerhope.com/htmcolor.htm to db/data/htmcolor.htm before migrating.
        (e.g. curl -L -o db/data/htmcolor.htm <URL>)
      MSG
    end

    html = File.read(local_path)
    doc  = Nokogiri::HTML(html)

    entries = []

    # 1) Major hexadecimal color codes
    if (major = doc.at_css("h2#major-color-codes"))
      table = major.xpath("following-sibling::table[1]").first
      table&.css("tr")&.each do |tr|
        tds = tr.css("td")
        next unless tds.size >= 4
        name1 = tds[0].text.strip
        code1 = tds[1].text[/#[0-9A-Fa-f]{6}/]
        name2 = tds[2].text.strip
        code2 = tds[3].text[/#[0-9A-Fa-f]{6}/]
        entries << normalize_row(name1, code1) if code1
        entries << normalize_row(name2, code2) if code2
      end
    end

    # 2) Color code chart
    if (chart = doc.at_css("h2#color-codes"))
      table = chart.xpath("following-sibling::table[1]").first
      table&.css("tr")&.each do |tr|
        tds = tr.css("td")
        next unless tds.size >= 2
        code = tds[0].text[/#[0-9A-Fa-f]{6}/]
        name = tds[1].text.strip
        next unless code && name

        # 軽く正規化（W3C 注記、or/スラッシュ以降などを落とす）
        name = name.sub(/\s*\(W3C\).*/i, "")
                   .sub(/\s+or.+$/i, "")
                   .sub(/\s*\/.+$/i, "")
                   .strip

        entries << normalize_row(name, code)
      end
    end

    # 検証 & 重複排除（name_key+color_code 単位）
    entries.select! { |e| e[:name].present? && e[:color_code] =~ /^#[0-9A-Fa-f]{6}$/ && e[:name_key].present? }
    uniq = {}
    entries.each do |e|
      key = "#{e[:name_key]}|#{e[:color_code].upcase}"
      uniq[key] ||= e
    end
    rows = uniq.values
    return if rows.empty?

    conn = ActiveRecord::Base.connection
    values_sql = rows.map { |e|
      "(#{conn.quote(e[:name])}, #{conn.quote(e[:name_key])}, #{conn.quote(e[:color_code].upcase)}, CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6))"
    }.join(",\n")

    execute <<~SQL
      INSERT INTO #{Master::Color.table_name} (name, name_key, color_code, created_at, updated_at)
      VALUES
      #{values_sql};
    SQL
  end

  # 例: "Light Slate / Gray (W3C)" → "light_slate_gray"
  def normalize_row(name, hex)
    key = name.to_s.parameterize(separator: "_") # ActiveSupport で非英数字→_、多重→1本化、前後_削除
    { name: name, name_key: key, color_code: hex }
  end
end