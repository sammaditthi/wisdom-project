// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'text_place.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EntryRef {

 int get page; int get entry;
/// Create a copy of EntryRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EntryRefCopyWith<EntryRef> get copyWith => _$EntryRefCopyWithImpl<EntryRef>(this as EntryRef, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EntryRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EntryRef&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.entry, _this.entry) || other.entry == _this.entry));
}


@override
int get hashCode {
  final _this = this as EntryRef;
  return Object.hash(runtimeType,_this.page,_this.entry);
}

@override
String toString() {
  final _this = this as EntryRef;
  return 'EntryRef(page: ${_this.page}, entry: ${_this.entry})';
}


}

/// @nodoc
abstract mixin class $EntryRefCopyWith<$Res>  {
  factory $EntryRefCopyWith(EntryRef value, $Res Function(EntryRef) _then) = _$EntryRefCopyWithImpl;
@useResult
$Res call({
 int page, int entry
});




}
/// @nodoc
class _$EntryRefCopyWithImpl<$Res>
    implements $EntryRefCopyWith<$Res> {
  _$EntryRefCopyWithImpl(this._self, this._then);

  final EntryRef _self;
  final $Res Function(EntryRef) _then;

/// Create a copy of EntryRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? page = null,Object? entry = null,}) {
  return _then(EntryRef(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,entry: null == entry ? _self.entry : entry // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [EntryRef].
extension EntryRefPatterns on EntryRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EntryRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EntryRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EntryRef value)  $default,){
final _that = this;
switch (_that) {
case _EntryRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EntryRef value)?  $default,){
final _that = this;
switch (_that) {
case _EntryRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int page,  int entry)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EntryRef() when $default != null:
return $default(_that.page,_that.entry);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int page,  int entry)  $default,) {final _that = this;
switch (_that) {
case _EntryRef():
return $default(_that.page,_that.entry);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int page,  int entry)?  $default,) {final _that = this;
switch (_that) {
case _EntryRef() when $default != null:
return $default(_that.page,_that.entry);case _:
  return null;

}
}

}

/// @nodoc


class _EntryRef extends EntryRef {
  const _EntryRef({required this.page, required this.entry}): super._();
  

@override final  int page;
@override final  int entry;

/// Create a copy of EntryRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EntryRefCopyWith<_EntryRef> get copyWith => __$EntryRefCopyWithImpl<_EntryRef>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EntryRef&&(identical(other.page, page) || other.page == page)&&(identical(other.entry, entry) || other.entry == entry));
}


@override
int get hashCode {
    return Object.hash(runtimeType,page,entry);
}

@override
String toString() {
    return 'EntryRef(page: $page, entry: $entry)';
}


}

/// @nodoc
abstract mixin class _$EntryRefCopyWith<$Res> implements $EntryRefCopyWith<$Res> {
  factory _$EntryRefCopyWith(_EntryRef value, $Res Function(_EntryRef) _then) = __$EntryRefCopyWithImpl;
@override @useResult
$Res call({
 int page, int entry
});




}
/// @nodoc
class __$EntryRefCopyWithImpl<$Res>
    implements _$EntryRefCopyWith<$Res> {
  __$EntryRefCopyWithImpl(this._self, this._then);

  final _EntryRef _self;
  final $Res Function(_EntryRef) _then;

/// Create a copy of EntryRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? page = null,Object? entry = null,}) {
  return _then(_EntryRef(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,entry: null == entry ? _self.entry : entry // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$TextPlace {

/// The sutta (tree node).
 String get nodeKey;/// The first paragraph; null for the whole sutta.
 EntryRef? get from;/// The last paragraph; null, or [from], for one paragraph.
 EntryRef? get to;/// The side the selection was made on, and so the language of [words].
 ContentLanguage? get language;/// The passage's first words, at most [maxWords] characters.
 String? get words;
/// Create a copy of TextPlace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TextPlaceCopyWith<TextPlace> get copyWith => _$TextPlaceCopyWithImpl<TextPlace>(this as TextPlace, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TextPlace;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TextPlace&&(identical(other.nodeKey, _this.nodeKey) || other.nodeKey == _this.nodeKey)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.words, _this.words) || other.words == _this.words));
}


@override
int get hashCode {
  final _this = this as TextPlace;
  return Object.hash(runtimeType,_this.nodeKey,_this.from,_this.to,_this.language,_this.words);
}

@override
String toString() {
  final _this = this as TextPlace;
  return 'TextPlace(nodeKey: ${_this.nodeKey}, from: ${_this.from}, to: ${_this.to}, language: ${_this.language}, words: ${_this.words})';
}


}

/// @nodoc
abstract mixin class $TextPlaceCopyWith<$Res>  {
  factory $TextPlaceCopyWith(TextPlace value, $Res Function(TextPlace) _then) = _$TextPlaceCopyWithImpl;
@useResult
$Res call({
 String nodeKey, EntryRef? from, EntryRef? to, ContentLanguage? language, String? words
});


$EntryRefCopyWith<$Res>? get from;$EntryRefCopyWith<$Res>? get to;

}
/// @nodoc
class _$TextPlaceCopyWithImpl<$Res>
    implements $TextPlaceCopyWith<$Res> {
  _$TextPlaceCopyWithImpl(this._self, this._then);

  final TextPlace _self;
  final $Res Function(TextPlace) _then;

/// Create a copy of TextPlace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nodeKey = null,Object? from = freezed,Object? to = freezed,Object? language = freezed,Object? words = freezed,}) {
  return _then(TextPlace(
nodeKey: null == nodeKey ? _self.nodeKey : nodeKey // ignore: cast_nullable_to_non_nullable
as String,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as EntryRef?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as EntryRef?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as ContentLanguage?,words: freezed == words ? _self.words : words // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of TextPlace
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryRefCopyWith<$Res>? get from {
    if (_self.from == null) {
    return null;
  }

  return $EntryRefCopyWith<$Res>(_self.from!, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of TextPlace
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryRefCopyWith<$Res>? get to {
    if (_self.to == null) {
    return null;
  }

  return $EntryRefCopyWith<$Res>(_self.to!, (value) {
    return _then(_self.copyWith(to: value));
  });
}
}


/// Adds pattern-matching-related methods to [TextPlace].
extension TextPlacePatterns on TextPlace {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TextPlace value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TextPlace() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TextPlace value)  $default,){
final _that = this;
switch (_that) {
case _TextPlace():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TextPlace value)?  $default,){
final _that = this;
switch (_that) {
case _TextPlace() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nodeKey,  EntryRef? from,  EntryRef? to,  ContentLanguage? language,  String? words)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TextPlace() when $default != null:
return $default(_that.nodeKey,_that.from,_that.to,_that.language,_that.words);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nodeKey,  EntryRef? from,  EntryRef? to,  ContentLanguage? language,  String? words)  $default,) {final _that = this;
switch (_that) {
case _TextPlace():
return $default(_that.nodeKey,_that.from,_that.to,_that.language,_that.words);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nodeKey,  EntryRef? from,  EntryRef? to,  ContentLanguage? language,  String? words)?  $default,) {final _that = this;
switch (_that) {
case _TextPlace() when $default != null:
return $default(_that.nodeKey,_that.from,_that.to,_that.language,_that.words);case _:
  return null;

}
}

}

/// @nodoc


class _TextPlace extends TextPlace {
  const _TextPlace({required this.nodeKey, this.from, this.to, this.language, this.words}): super._();
  

/// The sutta (tree node).
@override final  String nodeKey;
/// The first paragraph; null for the whole sutta.
@override final  EntryRef? from;
/// The last paragraph; null, or [from], for one paragraph.
@override final  EntryRef? to;
/// The side the selection was made on, and so the language of [words].
@override final  ContentLanguage? language;
/// The passage's first words, at most [maxWords] characters.
@override final  String? words;

/// Create a copy of TextPlace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TextPlaceCopyWith<_TextPlace> get copyWith => __$TextPlaceCopyWithImpl<_TextPlace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TextPlace&&(identical(other.nodeKey, nodeKey) || other.nodeKey == nodeKey)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.language, language) || other.language == language)&&(identical(other.words, words) || other.words == words));
}


@override
int get hashCode {
    return Object.hash(runtimeType,nodeKey,from,to,language,words);
}

@override
String toString() {
    return 'TextPlace(nodeKey: $nodeKey, from: $from, to: $to, language: $language, words: $words)';
}


}

/// @nodoc
abstract mixin class _$TextPlaceCopyWith<$Res> implements $TextPlaceCopyWith<$Res> {
  factory _$TextPlaceCopyWith(_TextPlace value, $Res Function(_TextPlace) _then) = __$TextPlaceCopyWithImpl;
@override @useResult
$Res call({
 String nodeKey, EntryRef? from, EntryRef? to, ContentLanguage? language, String? words
});


@override $EntryRefCopyWith<$Res>? get from;@override $EntryRefCopyWith<$Res>? get to;

}
/// @nodoc
class __$TextPlaceCopyWithImpl<$Res>
    implements _$TextPlaceCopyWith<$Res> {
  __$TextPlaceCopyWithImpl(this._self, this._then);

  final _TextPlace _self;
  final $Res Function(_TextPlace) _then;

/// Create a copy of TextPlace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nodeKey = null,Object? from = freezed,Object? to = freezed,Object? language = freezed,Object? words = freezed,}) {
  return _then(_TextPlace(
nodeKey: null == nodeKey ? _self.nodeKey : nodeKey // ignore: cast_nullable_to_non_nullable
as String,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as EntryRef?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as EntryRef?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as ContentLanguage?,words: freezed == words ? _self.words : words // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of TextPlace
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryRefCopyWith<$Res>? get from {
    if (_self.from == null) {
    return null;
  }

  return $EntryRefCopyWith<$Res>(_self.from!, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of TextPlace
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntryRefCopyWith<$Res>? get to {
    if (_self.to == null) {
    return null;
  }

  return $EntryRefCopyWith<$Res>(_self.to!, (value) {
    return _then(_self.copyWith(to: value));
  });
}
}

// dart format on
