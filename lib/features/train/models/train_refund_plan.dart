enum TrainRefundPlan {
  flex,
  standard,
}

extension TrainRefundPlanX on TrainRefundPlan {
  String get title {
    switch (this) {
      case TrainRefundPlan.flex:
        return 'Flex refund';
      case TrainRefundPlan.standard:
        return 'Standard';
    }
  }

  String get subtitle {
    switch (this) {
      case TrainRefundPlan.flex:
        return 'Full fare protection for cancellations';
      case TrainRefundPlan.standard:
        return 'Railway cancellation rules will apply';
    }
  }

  double get chargePerTraveller {
    switch (this) {
      case TrainRefundPlan.flex:
        return 189;
      case TrainRefundPlan.standard:
        return 0;
    }
  }
}
