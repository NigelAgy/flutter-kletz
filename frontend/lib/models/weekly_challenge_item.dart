class WeeklyChallengeItem{
  int id;
  String title;
  bool isCompleted;

  WeeklyChallengeItem(this.id, this.title, this.isCompleted);

  void setIsCompleted(){
    isCompleted = !isCompleted;
  }

  @override
  String toString() {
    return 'WeeklyChallengeItem(id: $id, title: "$title", isCompleted: $isCompleted)';
  }
}