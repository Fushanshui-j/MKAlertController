Pod::Spec.new do |s|
  s.name = 'MKAlertController'
  s.version = '1.0.0'
  s.summary = '支持普通文本、可点击富文本和自定义内容的居中弹窗控制器。'
  s.homepage = 'https://github.com/Fushanshui-j/MKAlertController'
  s.author = 'Fushanshui'
  s.license = { :type => 'Proprietary', :file => 'LICENSE' }
  s.source = { :git => 'https://github.com/Fushanshui-j/MKAlertController.git', :tag => s.version.to_s }
  s.ios.deployment_target = '16.0'
  s.swift_version = '6.0'
  s.source_files = 'Sources/MKAlertController/**/*.swift'
  s.dependency 'MKExtensions'
  s.dependency 'MKImageTitleButton'
  s.dependency 'SnapKit', '>= 5.7.1', '< 7.0'
  s.dependency 'VisualEffectView', '>= 5.0'
end
