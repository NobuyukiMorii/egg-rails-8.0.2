class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class
  acts_as_paranoid
  def self.inherited(subclass) # 子クラスが引数として渡されます。ApplicationRecord を継承した全ての子クラスに対して同じルールが適用されます。
    super
    subclass.table_name = subclass.to_s.gsub(/::/, '').underscore.pluralize
  end
end
