// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'pokemon_summary.dart';

class PokemonSummaryMapper extends ClassMapperBase<PokemonSummary> {
  PokemonSummaryMapper._();

  static PokemonSummaryMapper? _instance;
  static PokemonSummaryMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = PokemonSummaryMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'PokemonSummary';

  static String _$name(PokemonSummary v) => v.name;
  static const Field<PokemonSummary, String> _f$name = Field('name', _$name);
  static String _$url(PokemonSummary v) => v.url;
  static const Field<PokemonSummary, String> _f$url = Field('url', _$url);

  @override
  final MappableFields<PokemonSummary> fields = const {
    #name: _f$name,
    #url: _f$url,
  };

  static PokemonSummary _instantiate(DecodingData data) {
    return PokemonSummary(name: data.dec(_f$name), url: data.dec(_f$url));
  }

  @override
  final Function instantiate = _instantiate;

  static PokemonSummary fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<PokemonSummary>(map);
  }

  static PokemonSummary fromJson(String json) {
    return ensureInitialized().decodeJson<PokemonSummary>(json);
  }
}

mixin PokemonSummaryMappable {
  String toJson() {
    return PokemonSummaryMapper.ensureInitialized().encodeJson<PokemonSummary>(
      this as PokemonSummary,
    );
  }

  Map<String, dynamic> toMap() {
    return PokemonSummaryMapper.ensureInitialized().encodeMap<PokemonSummary>(
      this as PokemonSummary,
    );
  }

  PokemonSummaryCopyWith<PokemonSummary, PokemonSummary, PokemonSummary>
  get copyWith => _PokemonSummaryCopyWithImpl<PokemonSummary, PokemonSummary>(
    this as PokemonSummary,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return PokemonSummaryMapper.ensureInitialized().stringifyValue(
      this as PokemonSummary,
    );
  }

  @override
  bool operator ==(Object other) {
    return PokemonSummaryMapper.ensureInitialized().equalsValue(
      this as PokemonSummary,
      other,
    );
  }

  @override
  int get hashCode {
    return PokemonSummaryMapper.ensureInitialized().hashValue(
      this as PokemonSummary,
    );
  }
}

extension PokemonSummaryValueCopy<$R, $Out>
    on ObjectCopyWith<$R, PokemonSummary, $Out> {
  PokemonSummaryCopyWith<$R, PokemonSummary, $Out> get $asPokemonSummary =>
      $base.as((v, t, t2) => _PokemonSummaryCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class PokemonSummaryCopyWith<$R, $In extends PokemonSummary, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? name, String? url});
  PokemonSummaryCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _PokemonSummaryCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, PokemonSummary, $Out>
    implements PokemonSummaryCopyWith<$R, PokemonSummary, $Out> {
  _PokemonSummaryCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<PokemonSummary> $mapper =
      PokemonSummaryMapper.ensureInitialized();
  @override
  $R call({String? name, String? url}) => $apply(
    FieldCopyWithData({
      if (name != null) #name: name,
      if (url != null) #url: url,
    }),
  );
  @override
  PokemonSummary $make(CopyWithData data) => PokemonSummary(
    name: data.get(#name, or: $value.name),
    url: data.get(#url, or: $value.url),
  );

  @override
  PokemonSummaryCopyWith<$R2, PokemonSummary, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _PokemonSummaryCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class PokemonPageMapper extends ClassMapperBase<PokemonPage> {
  PokemonPageMapper._();

  static PokemonPageMapper? _instance;
  static PokemonPageMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = PokemonPageMapper._());
      PokemonSummaryMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'PokemonPage';

  static int _$count(PokemonPage v) => v.count;
  static const Field<PokemonPage, int> _f$count = Field('count', _$count);
  static String? _$next(PokemonPage v) => v.next;
  static const Field<PokemonPage, String> _f$next = Field('next', _$next);
  static String? _$previous(PokemonPage v) => v.previous;
  static const Field<PokemonPage, String> _f$previous = Field(
    'previous',
    _$previous,
  );
  static List<PokemonSummary> _$results(PokemonPage v) => v.results;
  static const Field<PokemonPage, List<PokemonSummary>> _f$results = Field(
    'results',
    _$results,
  );

  @override
  final MappableFields<PokemonPage> fields = const {
    #count: _f$count,
    #next: _f$next,
    #previous: _f$previous,
    #results: _f$results,
  };

  static PokemonPage _instantiate(DecodingData data) {
    return PokemonPage(
      count: data.dec(_f$count),
      next: data.dec(_f$next),
      previous: data.dec(_f$previous),
      results: data.dec(_f$results),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static PokemonPage fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<PokemonPage>(map);
  }

  static PokemonPage fromJson(String json) {
    return ensureInitialized().decodeJson<PokemonPage>(json);
  }
}

mixin PokemonPageMappable {
  String toJson() {
    return PokemonPageMapper.ensureInitialized().encodeJson<PokemonPage>(
      this as PokemonPage,
    );
  }

  Map<String, dynamic> toMap() {
    return PokemonPageMapper.ensureInitialized().encodeMap<PokemonPage>(
      this as PokemonPage,
    );
  }

  PokemonPageCopyWith<PokemonPage, PokemonPage, PokemonPage> get copyWith =>
      _PokemonPageCopyWithImpl<PokemonPage, PokemonPage>(
        this as PokemonPage,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return PokemonPageMapper.ensureInitialized().stringifyValue(
      this as PokemonPage,
    );
  }

  @override
  bool operator ==(Object other) {
    return PokemonPageMapper.ensureInitialized().equalsValue(
      this as PokemonPage,
      other,
    );
  }

  @override
  int get hashCode {
    return PokemonPageMapper.ensureInitialized().hashValue(this as PokemonPage);
  }
}

extension PokemonPageValueCopy<$R, $Out>
    on ObjectCopyWith<$R, PokemonPage, $Out> {
  PokemonPageCopyWith<$R, PokemonPage, $Out> get $asPokemonPage =>
      $base.as((v, t, t2) => _PokemonPageCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class PokemonPageCopyWith<$R, $In extends PokemonPage, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    PokemonSummary,
    PokemonSummaryCopyWith<$R, PokemonSummary, PokemonSummary>
  >
  get results;
  $R call({
    int? count,
    String? next,
    String? previous,
    List<PokemonSummary>? results,
  });
  PokemonPageCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _PokemonPageCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, PokemonPage, $Out>
    implements PokemonPageCopyWith<$R, PokemonPage, $Out> {
  _PokemonPageCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<PokemonPage> $mapper =
      PokemonPageMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    PokemonSummary,
    PokemonSummaryCopyWith<$R, PokemonSummary, PokemonSummary>
  >
  get results => ListCopyWith(
    $value.results,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(results: v),
  );
  @override
  $R call({
    int? count,
    Object? next = $none,
    Object? previous = $none,
    List<PokemonSummary>? results,
  }) => $apply(
    FieldCopyWithData({
      if (count != null) #count: count,
      if (next != $none) #next: next,
      if (previous != $none) #previous: previous,
      if (results != null) #results: results,
    }),
  );
  @override
  PokemonPage $make(CopyWithData data) => PokemonPage(
    count: data.get(#count, or: $value.count),
    next: data.get(#next, or: $value.next),
    previous: data.get(#previous, or: $value.previous),
    results: data.get(#results, or: $value.results),
  );

  @override
  PokemonPageCopyWith<$R2, PokemonPage, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _PokemonPageCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

