// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'read_mark.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReadMark {

/// The entry, and the mark's id: one mark per entry.
 String get nodeKey; ReadStatus get status;/// When [status] was set.
 DateTime get since;/// The canon text version the mark was made on.
 String get canon;
/// Create a copy of ReadMark
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReadMarkCopyWith<ReadMark> get copyWith => _$ReadMarkCopyWithImpl<ReadMark>(this as ReadMark, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReadMark;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReadMark&&(identical(other.nodeKey, _this.nodeKey) || other.nodeKey == _this.nodeKey)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.since, _this.since) || other.since == _this.since)&&(identical(other.canon, _this.canon) || other.canon == _this.canon));
}


@override
int get hashCode {
  final _this = this as ReadMark;
  return Object.hash(runtimeType,_this.nodeKey,_this.status,_this.since,_this.canon);
}

@override
String toString() {
  final _this = this as ReadMark;
  return 'ReadMark(nodeKey: ${_this.nodeKey}, status: ${_this.status}, since: ${_this.since}, canon: ${_this.canon})';
}


}

/// @nodoc
abstract mixin class $ReadMarkCopyWith<$Res>  {
  factory $ReadMarkCopyWith(ReadMark value, $Res Function(ReadMark) _then) = _$ReadMarkCopyWithImpl;
@useResult
$Res call({
 String nodeKey, ReadStatus status, DateTime since, String canon
});




}
/// @nodoc
class _$ReadMarkCopyWithImpl<$Res>
    implements $ReadMarkCopyWith<$Res> {
  _$ReadMarkCopyWithImpl(this._self, this._then);

  final ReadMark _self;
  final $Res Function(ReadMark) _then;

/// Create a copy of ReadMark
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nodeKey = null,Object? status = null,Object? since = null,Object? canon = null,}) {
  return _then(ReadMark(
nodeKey: null == nodeKey ? _self.nodeKey : nodeKey // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReadStatus,since: null == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime,canon: null == canon ? _self.canon : canon // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReadMark].
extension ReadMarkPatterns on ReadMark {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReadMark value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReadMark() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReadMark value)  $default,){
final _that = this;
switch (_that) {
case _ReadMark():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReadMark value)?  $default,){
final _that = this;
switch (_that) {
case _ReadMark() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nodeKey,  ReadStatus status,  DateTime since,  String canon)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReadMark() when $default != null:
return $default(_that.nodeKey,_that.status,_that.since,_that.canon);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nodeKey,  ReadStatus status,  DateTime since,  String canon)  $default,) {final _that = this;
switch (_that) {
case _ReadMark():
return $default(_that.nodeKey,_that.status,_that.since,_that.canon);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nodeKey,  ReadStatus status,  DateTime since,  String canon)?  $default,) {final _that = this;
switch (_that) {
case _ReadMark() when $default != null:
return $default(_that.nodeKey,_that.status,_that.since,_that.canon);case _:
  return null;

}
}

}

/// @nodoc


class _ReadMark implements ReadMark {
  const _ReadMark({required this.nodeKey, required this.status, required this.since, required this.canon});
  

/// The entry, and the mark's id: one mark per entry.
@override final  String nodeKey;
@override final  ReadStatus status;
/// When [status] was set.
@override final  DateTime since;
/// The canon text version the mark was made on.
@override final  String canon;

/// Create a copy of ReadMark
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReadMarkCopyWith<_ReadMark> get copyWith => __$ReadMarkCopyWithImpl<_ReadMark>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReadMark&&(identical(other.nodeKey, nodeKey) || other.nodeKey == nodeKey)&&(identical(other.status, status) || other.status == status)&&(identical(other.since, since) || other.since == since)&&(identical(other.canon, canon) || other.canon == canon));
}


@override
int get hashCode {
    return Object.hash(runtimeType,nodeKey,status,since,canon);
}

@override
String toString() {
    return 'ReadMark(nodeKey: $nodeKey, status: $status, since: $since, canon: $canon)';
}


}

/// @nodoc
abstract mixin class _$ReadMarkCopyWith<$Res> implements $ReadMarkCopyWith<$Res> {
  factory _$ReadMarkCopyWith(_ReadMark value, $Res Function(_ReadMark) _then) = __$ReadMarkCopyWithImpl;
@override @useResult
$Res call({
 String nodeKey, ReadStatus status, DateTime since, String canon
});




}
/// @nodoc
class __$ReadMarkCopyWithImpl<$Res>
    implements _$ReadMarkCopyWith<$Res> {
  __$ReadMarkCopyWithImpl(this._self, this._then);

  final _ReadMark _self;
  final $Res Function(_ReadMark) _then;

/// Create a copy of ReadMark
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nodeKey = null,Object? status = null,Object? since = null,Object? canon = null,}) {
  return _then(_ReadMark(
nodeKey: null == nodeKey ? _self.nodeKey : nodeKey // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReadStatus,since: null == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime,canon: null == canon ? _self.canon : canon // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
