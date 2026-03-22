String formatTargetType(String type) {

  switch (type) {

    case "student":
      return "Individual Student";

    case "batch":
      return "Selected Batch";

    case "multiple_batches":
      return "Multiple Batches";

    case "institute":
      return "Whole Institute";

    default:
      return type;
  }
}