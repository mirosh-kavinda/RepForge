// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SetMark {

 SetKind get kind; bool get toFailure;
/// Create a copy of SetMark
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetMarkCopyWith<SetMark> get copyWith => _$SetMarkCopyWithImpl<SetMark>(this as SetMark, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetMark&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.toFailure, toFailure) || other.toFailure == toFailure));
}


@override
int get hashCode => Object.hash(runtimeType,kind,toFailure);

@override
String toString() {
  return 'SetMark(kind: $kind, toFailure: $toFailure)';
}


}

/// @nodoc
abstract mixin class $SetMarkCopyWith<$Res>  {
  factory $SetMarkCopyWith(SetMark value, $Res Function(SetMark) _then) = _$SetMarkCopyWithImpl;
@useResult
$Res call({
 SetKind kind, bool toFailure
});




}
/// @nodoc
class _$SetMarkCopyWithImpl<$Res>
    implements $SetMarkCopyWith<$Res> {
  _$SetMarkCopyWithImpl(this._self, this._then);

  final SetMark _self;
  final $Res Function(SetMark) _then;

/// Create a copy of SetMark
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? toFailure = null,}) {
  return _then(_self.copyWith(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SetKind,toFailure: null == toFailure ? _self.toFailure : toFailure // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SetMark].
extension SetMarkPatterns on SetMark {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SetMark value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SetMark() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SetMark value)  $default,){
final _that = this;
switch (_that) {
case _SetMark():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SetMark value)?  $default,){
final _that = this;
switch (_that) {
case _SetMark() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SetKind kind,  bool toFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SetMark() when $default != null:
return $default(_that.kind,_that.toFailure);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SetKind kind,  bool toFailure)  $default,) {final _that = this;
switch (_that) {
case _SetMark():
return $default(_that.kind,_that.toFailure);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SetKind kind,  bool toFailure)?  $default,) {final _that = this;
switch (_that) {
case _SetMark() when $default != null:
return $default(_that.kind,_that.toFailure);case _:
  return null;

}
}

}

/// @nodoc


class _SetMark implements SetMark {
  const _SetMark({this.kind = SetKind.working, this.toFailure = false});
  

@override@JsonKey() final  SetKind kind;
@override@JsonKey() final  bool toFailure;

/// Create a copy of SetMark
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetMarkCopyWith<_SetMark> get copyWith => __$SetMarkCopyWithImpl<_SetMark>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetMark&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.toFailure, toFailure) || other.toFailure == toFailure));
}


@override
int get hashCode => Object.hash(runtimeType,kind,toFailure);

@override
String toString() {
  return 'SetMark(kind: $kind, toFailure: $toFailure)';
}


}

/// @nodoc
abstract mixin class _$SetMarkCopyWith<$Res> implements $SetMarkCopyWith<$Res> {
  factory _$SetMarkCopyWith(_SetMark value, $Res Function(_SetMark) _then) = __$SetMarkCopyWithImpl;
@override @useResult
$Res call({
 SetKind kind, bool toFailure
});




}
/// @nodoc
class __$SetMarkCopyWithImpl<$Res>
    implements _$SetMarkCopyWith<$Res> {
  __$SetMarkCopyWithImpl(this._self, this._then);

  final _SetMark _self;
  final $Res Function(_SetMark) _then;

/// Create a copy of SetMark
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? toFailure = null,}) {
  return _then(_SetMark(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SetKind,toFailure: null == toFailure ? _self.toFailure : toFailure // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$SessionExercise {

 String get id; String get exerciseId; String get name; int get plannedSets; TargetKind get kind; int get repMin; int get repMax; int get seconds; double? get targetKg;// "Body only" equipment: 0 kg reads Bodyweight (edge).
 bool get bodyweight;// LOG-03: rest after its sets, and the superset group it belongs to.
 int get restSec; String? get superset;// LOG-04 AC6: this workout's note on the exercise.
 String? get note;// LOG-04 AC1: by set number, for sets not logged yet.
 Map<int, SetMark> get marks;
/// Create a copy of SessionExercise
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionExerciseCopyWith<SessionExercise> get copyWith => _$SessionExerciseCopyWithImpl<SessionExercise>(this as SessionExercise, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionExercise&&(identical(other.id, id) || other.id == id)&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&(identical(other.name, name) || other.name == name)&&(identical(other.plannedSets, plannedSets) || other.plannedSets == plannedSets)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.repMin, repMin) || other.repMin == repMin)&&(identical(other.repMax, repMax) || other.repMax == repMax)&&(identical(other.seconds, seconds) || other.seconds == seconds)&&(identical(other.targetKg, targetKg) || other.targetKg == targetKg)&&(identical(other.bodyweight, bodyweight) || other.bodyweight == bodyweight)&&(identical(other.restSec, restSec) || other.restSec == restSec)&&(identical(other.superset, superset) || other.superset == superset)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.marks, marks));
}


@override
int get hashCode => Object.hash(runtimeType,id,exerciseId,name,plannedSets,kind,repMin,repMax,seconds,targetKg,bodyweight,restSec,superset,note,const DeepCollectionEquality().hash(marks));

@override
String toString() {
  return 'SessionExercise(id: $id, exerciseId: $exerciseId, name: $name, plannedSets: $plannedSets, kind: $kind, repMin: $repMin, repMax: $repMax, seconds: $seconds, targetKg: $targetKg, bodyweight: $bodyweight, restSec: $restSec, superset: $superset, note: $note, marks: $marks)';
}


}

/// @nodoc
abstract mixin class $SessionExerciseCopyWith<$Res>  {
  factory $SessionExerciseCopyWith(SessionExercise value, $Res Function(SessionExercise) _then) = _$SessionExerciseCopyWithImpl;
@useResult
$Res call({
 String id, String exerciseId, String name, int plannedSets, TargetKind kind, int repMin, int repMax, int seconds, double? targetKg, bool bodyweight, int restSec, String? superset, String? note, Map<int, SetMark> marks
});




}
/// @nodoc
class _$SessionExerciseCopyWithImpl<$Res>
    implements $SessionExerciseCopyWith<$Res> {
  _$SessionExerciseCopyWithImpl(this._self, this._then);

  final SessionExercise _self;
  final $Res Function(SessionExercise) _then;

/// Create a copy of SessionExercise
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? exerciseId = null,Object? name = null,Object? plannedSets = null,Object? kind = null,Object? repMin = null,Object? repMax = null,Object? seconds = null,Object? targetKg = freezed,Object? bodyweight = null,Object? restSec = null,Object? superset = freezed,Object? note = freezed,Object? marks = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,plannedSets: null == plannedSets ? _self.plannedSets : plannedSets // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TargetKind,repMin: null == repMin ? _self.repMin : repMin // ignore: cast_nullable_to_non_nullable
as int,repMax: null == repMax ? _self.repMax : repMax // ignore: cast_nullable_to_non_nullable
as int,seconds: null == seconds ? _self.seconds : seconds // ignore: cast_nullable_to_non_nullable
as int,targetKg: freezed == targetKg ? _self.targetKg : targetKg // ignore: cast_nullable_to_non_nullable
as double?,bodyweight: null == bodyweight ? _self.bodyweight : bodyweight // ignore: cast_nullable_to_non_nullable
as bool,restSec: null == restSec ? _self.restSec : restSec // ignore: cast_nullable_to_non_nullable
as int,superset: freezed == superset ? _self.superset : superset // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,marks: null == marks ? _self.marks : marks // ignore: cast_nullable_to_non_nullable
as Map<int, SetMark>,
  ));
}

}


/// Adds pattern-matching-related methods to [SessionExercise].
extension SessionExercisePatterns on SessionExercise {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SessionExercise value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SessionExercise() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SessionExercise value)  $default,){
final _that = this;
switch (_that) {
case _SessionExercise():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SessionExercise value)?  $default,){
final _that = this;
switch (_that) {
case _SessionExercise() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String exerciseId,  String name,  int plannedSets,  TargetKind kind,  int repMin,  int repMax,  int seconds,  double? targetKg,  bool bodyweight,  int restSec,  String? superset,  String? note,  Map<int, SetMark> marks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SessionExercise() when $default != null:
return $default(_that.id,_that.exerciseId,_that.name,_that.plannedSets,_that.kind,_that.repMin,_that.repMax,_that.seconds,_that.targetKg,_that.bodyweight,_that.restSec,_that.superset,_that.note,_that.marks);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String exerciseId,  String name,  int plannedSets,  TargetKind kind,  int repMin,  int repMax,  int seconds,  double? targetKg,  bool bodyweight,  int restSec,  String? superset,  String? note,  Map<int, SetMark> marks)  $default,) {final _that = this;
switch (_that) {
case _SessionExercise():
return $default(_that.id,_that.exerciseId,_that.name,_that.plannedSets,_that.kind,_that.repMin,_that.repMax,_that.seconds,_that.targetKg,_that.bodyweight,_that.restSec,_that.superset,_that.note,_that.marks);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String exerciseId,  String name,  int plannedSets,  TargetKind kind,  int repMin,  int repMax,  int seconds,  double? targetKg,  bool bodyweight,  int restSec,  String? superset,  String? note,  Map<int, SetMark> marks)?  $default,) {final _that = this;
switch (_that) {
case _SessionExercise() when $default != null:
return $default(_that.id,_that.exerciseId,_that.name,_that.plannedSets,_that.kind,_that.repMin,_that.repMax,_that.seconds,_that.targetKg,_that.bodyweight,_that.restSec,_that.superset,_that.note,_that.marks);case _:
  return null;

}
}

}

/// @nodoc


class _SessionExercise implements SessionExercise {
  const _SessionExercise({required this.id, required this.exerciseId, required this.name, this.plannedSets = 3, this.kind = TargetKind.reps, this.repMin = 8, this.repMax = 12, this.seconds = 45, this.targetKg, this.bodyweight = false, this.restSec = 120, this.superset, this.note, final  Map<int, SetMark> marks = const <int, SetMark>{}}): _marks = marks;
  

@override final  String id;
@override final  String exerciseId;
@override final  String name;
@override@JsonKey() final  int plannedSets;
@override@JsonKey() final  TargetKind kind;
@override@JsonKey() final  int repMin;
@override@JsonKey() final  int repMax;
@override@JsonKey() final  int seconds;
@override final  double? targetKg;
// "Body only" equipment: 0 kg reads Bodyweight (edge).
@override@JsonKey() final  bool bodyweight;
// LOG-03: rest after its sets, and the superset group it belongs to.
@override@JsonKey() final  int restSec;
@override final  String? superset;
// LOG-04 AC6: this workout's note on the exercise.
@override final  String? note;
// LOG-04 AC1: by set number, for sets not logged yet.
 final  Map<int, SetMark> _marks;
// LOG-04 AC1: by set number, for sets not logged yet.
@override@JsonKey() Map<int, SetMark> get marks {
  if (_marks is EqualUnmodifiableMapView) return _marks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_marks);
}


/// Create a copy of SessionExercise
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionExerciseCopyWith<_SessionExercise> get copyWith => __$SessionExerciseCopyWithImpl<_SessionExercise>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionExercise&&(identical(other.id, id) || other.id == id)&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&(identical(other.name, name) || other.name == name)&&(identical(other.plannedSets, plannedSets) || other.plannedSets == plannedSets)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.repMin, repMin) || other.repMin == repMin)&&(identical(other.repMax, repMax) || other.repMax == repMax)&&(identical(other.seconds, seconds) || other.seconds == seconds)&&(identical(other.targetKg, targetKg) || other.targetKg == targetKg)&&(identical(other.bodyweight, bodyweight) || other.bodyweight == bodyweight)&&(identical(other.restSec, restSec) || other.restSec == restSec)&&(identical(other.superset, superset) || other.superset == superset)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other._marks, _marks));
}


@override
int get hashCode => Object.hash(runtimeType,id,exerciseId,name,plannedSets,kind,repMin,repMax,seconds,targetKg,bodyweight,restSec,superset,note,const DeepCollectionEquality().hash(_marks));

@override
String toString() {
  return 'SessionExercise(id: $id, exerciseId: $exerciseId, name: $name, plannedSets: $plannedSets, kind: $kind, repMin: $repMin, repMax: $repMax, seconds: $seconds, targetKg: $targetKg, bodyweight: $bodyweight, restSec: $restSec, superset: $superset, note: $note, marks: $marks)';
}


}

/// @nodoc
abstract mixin class _$SessionExerciseCopyWith<$Res> implements $SessionExerciseCopyWith<$Res> {
  factory _$SessionExerciseCopyWith(_SessionExercise value, $Res Function(_SessionExercise) _then) = __$SessionExerciseCopyWithImpl;
@override @useResult
$Res call({
 String id, String exerciseId, String name, int plannedSets, TargetKind kind, int repMin, int repMax, int seconds, double? targetKg, bool bodyweight, int restSec, String? superset, String? note, Map<int, SetMark> marks
});




}
/// @nodoc
class __$SessionExerciseCopyWithImpl<$Res>
    implements _$SessionExerciseCopyWith<$Res> {
  __$SessionExerciseCopyWithImpl(this._self, this._then);

  final _SessionExercise _self;
  final $Res Function(_SessionExercise) _then;

/// Create a copy of SessionExercise
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? exerciseId = null,Object? name = null,Object? plannedSets = null,Object? kind = null,Object? repMin = null,Object? repMax = null,Object? seconds = null,Object? targetKg = freezed,Object? bodyweight = null,Object? restSec = null,Object? superset = freezed,Object? note = freezed,Object? marks = null,}) {
  return _then(_SessionExercise(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,plannedSets: null == plannedSets ? _self.plannedSets : plannedSets // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TargetKind,repMin: null == repMin ? _self.repMin : repMin // ignore: cast_nullable_to_non_nullable
as int,repMax: null == repMax ? _self.repMax : repMax // ignore: cast_nullable_to_non_nullable
as int,seconds: null == seconds ? _self.seconds : seconds // ignore: cast_nullable_to_non_nullable
as int,targetKg: freezed == targetKg ? _self.targetKg : targetKg // ignore: cast_nullable_to_non_nullable
as double?,bodyweight: null == bodyweight ? _self.bodyweight : bodyweight // ignore: cast_nullable_to_non_nullable
as bool,restSec: null == restSec ? _self.restSec : restSec // ignore: cast_nullable_to_non_nullable
as int,superset: freezed == superset ? _self.superset : superset // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,marks: null == marks ? _self._marks : marks // ignore: cast_nullable_to_non_nullable
as Map<int, SetMark>,
  ));
}


}

/// @nodoc
mixin _$LoggedSet {

 String get id;// The SessionExercise row it belongs to.
 String get rowId; String get exerciseId;// 1-based within its row.
 int get setNo; double get kg; int? get reps; int? get seconds;// LOG-02: stored at Finish; worked out on screen while in progress.
 bool get isPr; SetKind get kind; bool get toFailure;
/// Create a copy of LoggedSet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoggedSetCopyWith<LoggedSet> get copyWith => _$LoggedSetCopyWithImpl<LoggedSet>(this as LoggedSet, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoggedSet&&(identical(other.id, id) || other.id == id)&&(identical(other.rowId, rowId) || other.rowId == rowId)&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&(identical(other.setNo, setNo) || other.setNo == setNo)&&(identical(other.kg, kg) || other.kg == kg)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.seconds, seconds) || other.seconds == seconds)&&(identical(other.isPr, isPr) || other.isPr == isPr)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.toFailure, toFailure) || other.toFailure == toFailure));
}


@override
int get hashCode => Object.hash(runtimeType,id,rowId,exerciseId,setNo,kg,reps,seconds,isPr,kind,toFailure);

@override
String toString() {
  return 'LoggedSet(id: $id, rowId: $rowId, exerciseId: $exerciseId, setNo: $setNo, kg: $kg, reps: $reps, seconds: $seconds, isPr: $isPr, kind: $kind, toFailure: $toFailure)';
}


}

/// @nodoc
abstract mixin class $LoggedSetCopyWith<$Res>  {
  factory $LoggedSetCopyWith(LoggedSet value, $Res Function(LoggedSet) _then) = _$LoggedSetCopyWithImpl;
@useResult
$Res call({
 String id, String rowId, String exerciseId, int setNo, double kg, int? reps, int? seconds, bool isPr, SetKind kind, bool toFailure
});




}
/// @nodoc
class _$LoggedSetCopyWithImpl<$Res>
    implements $LoggedSetCopyWith<$Res> {
  _$LoggedSetCopyWithImpl(this._self, this._then);

  final LoggedSet _self;
  final $Res Function(LoggedSet) _then;

/// Create a copy of LoggedSet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? rowId = null,Object? exerciseId = null,Object? setNo = null,Object? kg = null,Object? reps = freezed,Object? seconds = freezed,Object? isPr = null,Object? kind = null,Object? toFailure = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rowId: null == rowId ? _self.rowId : rowId // ignore: cast_nullable_to_non_nullable
as String,exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,setNo: null == setNo ? _self.setNo : setNo // ignore: cast_nullable_to_non_nullable
as int,kg: null == kg ? _self.kg : kg // ignore: cast_nullable_to_non_nullable
as double,reps: freezed == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int?,seconds: freezed == seconds ? _self.seconds : seconds // ignore: cast_nullable_to_non_nullable
as int?,isPr: null == isPr ? _self.isPr : isPr // ignore: cast_nullable_to_non_nullable
as bool,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SetKind,toFailure: null == toFailure ? _self.toFailure : toFailure // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [LoggedSet].
extension LoggedSetPatterns on LoggedSet {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoggedSet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoggedSet() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoggedSet value)  $default,){
final _that = this;
switch (_that) {
case _LoggedSet():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoggedSet value)?  $default,){
final _that = this;
switch (_that) {
case _LoggedSet() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String rowId,  String exerciseId,  int setNo,  double kg,  int? reps,  int? seconds,  bool isPr,  SetKind kind,  bool toFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoggedSet() when $default != null:
return $default(_that.id,_that.rowId,_that.exerciseId,_that.setNo,_that.kg,_that.reps,_that.seconds,_that.isPr,_that.kind,_that.toFailure);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String rowId,  String exerciseId,  int setNo,  double kg,  int? reps,  int? seconds,  bool isPr,  SetKind kind,  bool toFailure)  $default,) {final _that = this;
switch (_that) {
case _LoggedSet():
return $default(_that.id,_that.rowId,_that.exerciseId,_that.setNo,_that.kg,_that.reps,_that.seconds,_that.isPr,_that.kind,_that.toFailure);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String rowId,  String exerciseId,  int setNo,  double kg,  int? reps,  int? seconds,  bool isPr,  SetKind kind,  bool toFailure)?  $default,) {final _that = this;
switch (_that) {
case _LoggedSet() when $default != null:
return $default(_that.id,_that.rowId,_that.exerciseId,_that.setNo,_that.kg,_that.reps,_that.seconds,_that.isPr,_that.kind,_that.toFailure);case _:
  return null;

}
}

}

/// @nodoc


class _LoggedSet implements LoggedSet {
  const _LoggedSet({required this.id, required this.rowId, required this.exerciseId, required this.setNo, required this.kg, this.reps, this.seconds, this.isPr = false, this.kind = SetKind.working, this.toFailure = false});
  

@override final  String id;
// The SessionExercise row it belongs to.
@override final  String rowId;
@override final  String exerciseId;
// 1-based within its row.
@override final  int setNo;
@override final  double kg;
@override final  int? reps;
@override final  int? seconds;
// LOG-02: stored at Finish; worked out on screen while in progress.
@override@JsonKey() final  bool isPr;
@override@JsonKey() final  SetKind kind;
@override@JsonKey() final  bool toFailure;

/// Create a copy of LoggedSet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoggedSetCopyWith<_LoggedSet> get copyWith => __$LoggedSetCopyWithImpl<_LoggedSet>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoggedSet&&(identical(other.id, id) || other.id == id)&&(identical(other.rowId, rowId) || other.rowId == rowId)&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&(identical(other.setNo, setNo) || other.setNo == setNo)&&(identical(other.kg, kg) || other.kg == kg)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.seconds, seconds) || other.seconds == seconds)&&(identical(other.isPr, isPr) || other.isPr == isPr)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.toFailure, toFailure) || other.toFailure == toFailure));
}


@override
int get hashCode => Object.hash(runtimeType,id,rowId,exerciseId,setNo,kg,reps,seconds,isPr,kind,toFailure);

@override
String toString() {
  return 'LoggedSet(id: $id, rowId: $rowId, exerciseId: $exerciseId, setNo: $setNo, kg: $kg, reps: $reps, seconds: $seconds, isPr: $isPr, kind: $kind, toFailure: $toFailure)';
}


}

/// @nodoc
abstract mixin class _$LoggedSetCopyWith<$Res> implements $LoggedSetCopyWith<$Res> {
  factory _$LoggedSetCopyWith(_LoggedSet value, $Res Function(_LoggedSet) _then) = __$LoggedSetCopyWithImpl;
@override @useResult
$Res call({
 String id, String rowId, String exerciseId, int setNo, double kg, int? reps, int? seconds, bool isPr, SetKind kind, bool toFailure
});




}
/// @nodoc
class __$LoggedSetCopyWithImpl<$Res>
    implements _$LoggedSetCopyWith<$Res> {
  __$LoggedSetCopyWithImpl(this._self, this._then);

  final _LoggedSet _self;
  final $Res Function(_LoggedSet) _then;

/// Create a copy of LoggedSet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? rowId = null,Object? exerciseId = null,Object? setNo = null,Object? kg = null,Object? reps = freezed,Object? seconds = freezed,Object? isPr = null,Object? kind = null,Object? toFailure = null,}) {
  return _then(_LoggedSet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rowId: null == rowId ? _self.rowId : rowId // ignore: cast_nullable_to_non_nullable
as String,exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,setNo: null == setNo ? _self.setNo : setNo // ignore: cast_nullable_to_non_nullable
as int,kg: null == kg ? _self.kg : kg // ignore: cast_nullable_to_non_nullable
as double,reps: freezed == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int?,seconds: freezed == seconds ? _self.seconds : seconds // ignore: cast_nullable_to_non_nullable
as int?,isPr: null == isPr ? _self.isPr : isPr // ignore: cast_nullable_to_non_nullable
as bool,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SetKind,toFailure: null == toFailure ? _self.toFailure : toFailure // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$WorkoutSession {

 String get id; String get name; List<SessionExercise> get exercises; DateTime get date; DateTime get startedAt; List<LoggedSet> get sets; String? get templateId;// The cycle day it was started for; Finish marks it done (AC9).
 String? get cycleId; String? get dayId; int? get dayIndex; DateTime? get endedAt;// LOG-07: when the latest set was logged, for a workout left open.
 DateTime? get lastSetAt;// LOG-03: the rest in progress, if any (rules in rest_timer.dart).
 Rest? get rest;// LOG-05: added on the summary after Finish.
 String? get note;// LOG-06: 1–5, or null.
 int? get effort;
/// Create a copy of WorkoutSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutSessionCopyWith<WorkoutSession> get copyWith => _$WorkoutSessionCopyWithImpl<WorkoutSession>(this as WorkoutSession, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutSession&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.exercises, exercises)&&(identical(other.date, date) || other.date == date)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&const DeepCollectionEquality().equals(other.sets, sets)&&(identical(other.templateId, templateId) || other.templateId == templateId)&&(identical(other.cycleId, cycleId) || other.cycleId == cycleId)&&(identical(other.dayId, dayId) || other.dayId == dayId)&&(identical(other.dayIndex, dayIndex) || other.dayIndex == dayIndex)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.lastSetAt, lastSetAt) || other.lastSetAt == lastSetAt)&&(identical(other.rest, rest) || other.rest == rest)&&(identical(other.note, note) || other.note == note)&&(identical(other.effort, effort) || other.effort == effort));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(exercises),date,startedAt,const DeepCollectionEquality().hash(sets),templateId,cycleId,dayId,dayIndex,endedAt,lastSetAt,rest,note,effort);

@override
String toString() {
  return 'WorkoutSession(id: $id, name: $name, exercises: $exercises, date: $date, startedAt: $startedAt, sets: $sets, templateId: $templateId, cycleId: $cycleId, dayId: $dayId, dayIndex: $dayIndex, endedAt: $endedAt, lastSetAt: $lastSetAt, rest: $rest, note: $note, effort: $effort)';
}


}

/// @nodoc
abstract mixin class $WorkoutSessionCopyWith<$Res>  {
  factory $WorkoutSessionCopyWith(WorkoutSession value, $Res Function(WorkoutSession) _then) = _$WorkoutSessionCopyWithImpl;
@useResult
$Res call({
 String id, String name, List<SessionExercise> exercises, DateTime date, DateTime startedAt, List<LoggedSet> sets, String? templateId, String? cycleId, String? dayId, int? dayIndex, DateTime? endedAt, DateTime? lastSetAt, Rest? rest, String? note, int? effort
});


$RestCopyWith<$Res>? get rest;

}
/// @nodoc
class _$WorkoutSessionCopyWithImpl<$Res>
    implements $WorkoutSessionCopyWith<$Res> {
  _$WorkoutSessionCopyWithImpl(this._self, this._then);

  final WorkoutSession _self;
  final $Res Function(WorkoutSession) _then;

/// Create a copy of WorkoutSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? exercises = null,Object? date = null,Object? startedAt = null,Object? sets = null,Object? templateId = freezed,Object? cycleId = freezed,Object? dayId = freezed,Object? dayIndex = freezed,Object? endedAt = freezed,Object? lastSetAt = freezed,Object? rest = freezed,Object? note = freezed,Object? effort = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exercises: null == exercises ? _self.exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<SessionExercise>,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as List<LoggedSet>,templateId: freezed == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String?,cycleId: freezed == cycleId ? _self.cycleId : cycleId // ignore: cast_nullable_to_non_nullable
as String?,dayId: freezed == dayId ? _self.dayId : dayId // ignore: cast_nullable_to_non_nullable
as String?,dayIndex: freezed == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastSetAt: freezed == lastSetAt ? _self.lastSetAt : lastSetAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rest: freezed == rest ? _self.rest : rest // ignore: cast_nullable_to_non_nullable
as Rest?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,effort: freezed == effort ? _self.effort : effort // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of WorkoutSession
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RestCopyWith<$Res>? get rest {
    if (_self.rest == null) {
    return null;
  }

  return $RestCopyWith<$Res>(_self.rest!, (value) {
    return _then(_self.copyWith(rest: value));
  });
}
}


/// Adds pattern-matching-related methods to [WorkoutSession].
extension WorkoutSessionPatterns on WorkoutSession {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutSession() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutSession value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutSession():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutSession value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutSession() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  List<SessionExercise> exercises,  DateTime date,  DateTime startedAt,  List<LoggedSet> sets,  String? templateId,  String? cycleId,  String? dayId,  int? dayIndex,  DateTime? endedAt,  DateTime? lastSetAt,  Rest? rest,  String? note,  int? effort)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutSession() when $default != null:
return $default(_that.id,_that.name,_that.exercises,_that.date,_that.startedAt,_that.sets,_that.templateId,_that.cycleId,_that.dayId,_that.dayIndex,_that.endedAt,_that.lastSetAt,_that.rest,_that.note,_that.effort);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  List<SessionExercise> exercises,  DateTime date,  DateTime startedAt,  List<LoggedSet> sets,  String? templateId,  String? cycleId,  String? dayId,  int? dayIndex,  DateTime? endedAt,  DateTime? lastSetAt,  Rest? rest,  String? note,  int? effort)  $default,) {final _that = this;
switch (_that) {
case _WorkoutSession():
return $default(_that.id,_that.name,_that.exercises,_that.date,_that.startedAt,_that.sets,_that.templateId,_that.cycleId,_that.dayId,_that.dayIndex,_that.endedAt,_that.lastSetAt,_that.rest,_that.note,_that.effort);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  List<SessionExercise> exercises,  DateTime date,  DateTime startedAt,  List<LoggedSet> sets,  String? templateId,  String? cycleId,  String? dayId,  int? dayIndex,  DateTime? endedAt,  DateTime? lastSetAt,  Rest? rest,  String? note,  int? effort)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutSession() when $default != null:
return $default(_that.id,_that.name,_that.exercises,_that.date,_that.startedAt,_that.sets,_that.templateId,_that.cycleId,_that.dayId,_that.dayIndex,_that.endedAt,_that.lastSetAt,_that.rest,_that.note,_that.effort);case _:
  return null;

}
}

}

/// @nodoc


class _WorkoutSession extends WorkoutSession {
  const _WorkoutSession({required this.id, required this.name, required final  List<SessionExercise> exercises, required this.date, required this.startedAt, final  List<LoggedSet> sets = const <LoggedSet>[], this.templateId, this.cycleId, this.dayId, this.dayIndex, this.endedAt, this.lastSetAt, this.rest, this.note, this.effort}): _exercises = exercises,_sets = sets,super._();
  

@override final  String id;
@override final  String name;
 final  List<SessionExercise> _exercises;
@override List<SessionExercise> get exercises {
  if (_exercises is EqualUnmodifiableListView) return _exercises;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exercises);
}

@override final  DateTime date;
@override final  DateTime startedAt;
 final  List<LoggedSet> _sets;
@override@JsonKey() List<LoggedSet> get sets {
  if (_sets is EqualUnmodifiableListView) return _sets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sets);
}

@override final  String? templateId;
// The cycle day it was started for; Finish marks it done (AC9).
@override final  String? cycleId;
@override final  String? dayId;
@override final  int? dayIndex;
@override final  DateTime? endedAt;
// LOG-07: when the latest set was logged, for a workout left open.
@override final  DateTime? lastSetAt;
// LOG-03: the rest in progress, if any (rules in rest_timer.dart).
@override final  Rest? rest;
// LOG-05: added on the summary after Finish.
@override final  String? note;
// LOG-06: 1–5, or null.
@override final  int? effort;

/// Create a copy of WorkoutSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutSessionCopyWith<_WorkoutSession> get copyWith => __$WorkoutSessionCopyWithImpl<_WorkoutSession>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutSession&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other._exercises, _exercises)&&(identical(other.date, date) || other.date == date)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&const DeepCollectionEquality().equals(other._sets, _sets)&&(identical(other.templateId, templateId) || other.templateId == templateId)&&(identical(other.cycleId, cycleId) || other.cycleId == cycleId)&&(identical(other.dayId, dayId) || other.dayId == dayId)&&(identical(other.dayIndex, dayIndex) || other.dayIndex == dayIndex)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.lastSetAt, lastSetAt) || other.lastSetAt == lastSetAt)&&(identical(other.rest, rest) || other.rest == rest)&&(identical(other.note, note) || other.note == note)&&(identical(other.effort, effort) || other.effort == effort));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(_exercises),date,startedAt,const DeepCollectionEquality().hash(_sets),templateId,cycleId,dayId,dayIndex,endedAt,lastSetAt,rest,note,effort);

@override
String toString() {
  return 'WorkoutSession(id: $id, name: $name, exercises: $exercises, date: $date, startedAt: $startedAt, sets: $sets, templateId: $templateId, cycleId: $cycleId, dayId: $dayId, dayIndex: $dayIndex, endedAt: $endedAt, lastSetAt: $lastSetAt, rest: $rest, note: $note, effort: $effort)';
}


}

/// @nodoc
abstract mixin class _$WorkoutSessionCopyWith<$Res> implements $WorkoutSessionCopyWith<$Res> {
  factory _$WorkoutSessionCopyWith(_WorkoutSession value, $Res Function(_WorkoutSession) _then) = __$WorkoutSessionCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, List<SessionExercise> exercises, DateTime date, DateTime startedAt, List<LoggedSet> sets, String? templateId, String? cycleId, String? dayId, int? dayIndex, DateTime? endedAt, DateTime? lastSetAt, Rest? rest, String? note, int? effort
});


@override $RestCopyWith<$Res>? get rest;

}
/// @nodoc
class __$WorkoutSessionCopyWithImpl<$Res>
    implements _$WorkoutSessionCopyWith<$Res> {
  __$WorkoutSessionCopyWithImpl(this._self, this._then);

  final _WorkoutSession _self;
  final $Res Function(_WorkoutSession) _then;

/// Create a copy of WorkoutSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? exercises = null,Object? date = null,Object? startedAt = null,Object? sets = null,Object? templateId = freezed,Object? cycleId = freezed,Object? dayId = freezed,Object? dayIndex = freezed,Object? endedAt = freezed,Object? lastSetAt = freezed,Object? rest = freezed,Object? note = freezed,Object? effort = freezed,}) {
  return _then(_WorkoutSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exercises: null == exercises ? _self._exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<SessionExercise>,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,sets: null == sets ? _self._sets : sets // ignore: cast_nullable_to_non_nullable
as List<LoggedSet>,templateId: freezed == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String?,cycleId: freezed == cycleId ? _self.cycleId : cycleId // ignore: cast_nullable_to_non_nullable
as String?,dayId: freezed == dayId ? _self.dayId : dayId // ignore: cast_nullable_to_non_nullable
as String?,dayIndex: freezed == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastSetAt: freezed == lastSetAt ? _self.lastSetAt : lastSetAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rest: freezed == rest ? _self.rest : rest // ignore: cast_nullable_to_non_nullable
as Rest?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,effort: freezed == effort ? _self.effort : effort // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of WorkoutSession
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RestCopyWith<$Res>? get rest {
    if (_self.rest == null) {
    return null;
  }

  return $RestCopyWith<$Res>(_self.rest!, (value) {
    return _then(_self.copyWith(rest: value));
  });
}
}

/// @nodoc
mixin _$Rest {

 DateTime? get endsAt; int? get pausedLeftMs; String? get nextRowId; int? get nextSetNo;
/// Create a copy of Rest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RestCopyWith<Rest> get copyWith => _$RestCopyWithImpl<Rest>(this as Rest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Rest&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.pausedLeftMs, pausedLeftMs) || other.pausedLeftMs == pausedLeftMs)&&(identical(other.nextRowId, nextRowId) || other.nextRowId == nextRowId)&&(identical(other.nextSetNo, nextSetNo) || other.nextSetNo == nextSetNo));
}


@override
int get hashCode => Object.hash(runtimeType,endsAt,pausedLeftMs,nextRowId,nextSetNo);

@override
String toString() {
  return 'Rest(endsAt: $endsAt, pausedLeftMs: $pausedLeftMs, nextRowId: $nextRowId, nextSetNo: $nextSetNo)';
}


}

/// @nodoc
abstract mixin class $RestCopyWith<$Res>  {
  factory $RestCopyWith(Rest value, $Res Function(Rest) _then) = _$RestCopyWithImpl;
@useResult
$Res call({
 DateTime? endsAt, int? pausedLeftMs, String? nextRowId, int? nextSetNo
});




}
/// @nodoc
class _$RestCopyWithImpl<$Res>
    implements $RestCopyWith<$Res> {
  _$RestCopyWithImpl(this._self, this._then);

  final Rest _self;
  final $Res Function(Rest) _then;

/// Create a copy of Rest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? endsAt = freezed,Object? pausedLeftMs = freezed,Object? nextRowId = freezed,Object? nextSetNo = freezed,}) {
  return _then(_self.copyWith(
endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pausedLeftMs: freezed == pausedLeftMs ? _self.pausedLeftMs : pausedLeftMs // ignore: cast_nullable_to_non_nullable
as int?,nextRowId: freezed == nextRowId ? _self.nextRowId : nextRowId // ignore: cast_nullable_to_non_nullable
as String?,nextSetNo: freezed == nextSetNo ? _self.nextSetNo : nextSetNo // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [Rest].
extension RestPatterns on Rest {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Rest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Rest() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Rest value)  $default,){
final _that = this;
switch (_that) {
case _Rest():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Rest value)?  $default,){
final _that = this;
switch (_that) {
case _Rest() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime? endsAt,  int? pausedLeftMs,  String? nextRowId,  int? nextSetNo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Rest() when $default != null:
return $default(_that.endsAt,_that.pausedLeftMs,_that.nextRowId,_that.nextSetNo);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime? endsAt,  int? pausedLeftMs,  String? nextRowId,  int? nextSetNo)  $default,) {final _that = this;
switch (_that) {
case _Rest():
return $default(_that.endsAt,_that.pausedLeftMs,_that.nextRowId,_that.nextSetNo);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime? endsAt,  int? pausedLeftMs,  String? nextRowId,  int? nextSetNo)?  $default,) {final _that = this;
switch (_that) {
case _Rest() when $default != null:
return $default(_that.endsAt,_that.pausedLeftMs,_that.nextRowId,_that.nextSetNo);case _:
  return null;

}
}

}

/// @nodoc


class _Rest implements Rest {
  const _Rest({this.endsAt, this.pausedLeftMs, this.nextRowId, this.nextSetNo});
  

@override final  DateTime? endsAt;
@override final  int? pausedLeftMs;
@override final  String? nextRowId;
@override final  int? nextSetNo;

/// Create a copy of Rest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RestCopyWith<_Rest> get copyWith => __$RestCopyWithImpl<_Rest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Rest&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.pausedLeftMs, pausedLeftMs) || other.pausedLeftMs == pausedLeftMs)&&(identical(other.nextRowId, nextRowId) || other.nextRowId == nextRowId)&&(identical(other.nextSetNo, nextSetNo) || other.nextSetNo == nextSetNo));
}


@override
int get hashCode => Object.hash(runtimeType,endsAt,pausedLeftMs,nextRowId,nextSetNo);

@override
String toString() {
  return 'Rest(endsAt: $endsAt, pausedLeftMs: $pausedLeftMs, nextRowId: $nextRowId, nextSetNo: $nextSetNo)';
}


}

/// @nodoc
abstract mixin class _$RestCopyWith<$Res> implements $RestCopyWith<$Res> {
  factory _$RestCopyWith(_Rest value, $Res Function(_Rest) _then) = __$RestCopyWithImpl;
@override @useResult
$Res call({
 DateTime? endsAt, int? pausedLeftMs, String? nextRowId, int? nextSetNo
});




}
/// @nodoc
class __$RestCopyWithImpl<$Res>
    implements _$RestCopyWith<$Res> {
  __$RestCopyWithImpl(this._self, this._then);

  final _Rest _self;
  final $Res Function(_Rest) _then;

/// Create a copy of Rest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? endsAt = freezed,Object? pausedLeftMs = freezed,Object? nextRowId = freezed,Object? nextSetNo = freezed,}) {
  return _then(_Rest(
endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pausedLeftMs: freezed == pausedLeftMs ? _self.pausedLeftMs : pausedLeftMs // ignore: cast_nullable_to_non_nullable
as int?,nextRowId: freezed == nextRowId ? _self.nextRowId : nextRowId // ignore: cast_nullable_to_non_nullable
as String?,nextSetNo: freezed == nextSetNo ? _self.nextSetNo : nextSetNo // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
