enum DayType {
  weekday('Weekday'),
  weekend('Weekend');

  const DayType(this.label);
  final String label;
}

class PricingRule {
  const PricingRule({
    required this.sessionTemplateId,
    required this.dayType,
    required this.pricePaise,
  });

  final String sessionTemplateId;
  final DayType dayType;
  final int pricePaise;

  PricingRule copyWith({int? pricePaise}) => PricingRule(
        sessionTemplateId: sessionTemplateId,
        dayType: dayType,
        pricePaise: pricePaise ?? this.pricePaise,
      );
}
