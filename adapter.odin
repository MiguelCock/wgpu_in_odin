package engine

import "vendor:wgpu"
import "core:fmt"

request_adapter :: proc(instance: wgpu.Instance, surface: wgpu.Surface) -> wgpu.Adapter {
	options: wgpu.RequestAdapterOptions
	options.nextInChain = nil
	options.compatibleSurface = surface
	
	UserData :: struct {
		adapter: wgpu.Adapter,
		requestEnded: bool,
	}
	
	data : UserData
	
	onrequestend :: proc "c" (status: wgpu.RequestAdapterStatus, adapter: wgpu.Adapter, message: string, userdata1: rawptr, userdata2: rawptr) {
		data := cast(^UserData)userdata1
		if status == .Success && adapter != nil {
			data.adapter = adapter
		} else {
			data.adapter = nil
		}
		
		data.requestEnded = true
	}
	
	info := wgpu.RequestAdapterCallbackInfo{
		nextInChain = nil,
		mode = wgpu.CallbackMode.WaitAnyOnly,
		callback = onrequestend,
		userdata1 = &data,
	}
	
	wgpu.InstanceRequestAdapter(instance, &options, info)

	if data.adapter == nil {
		panic("request adapter failure")
	}
	
	return data.adapter
}

print_adapter_info :: proc(adapter: wgpu.Adapter) {
	// ========= adapter limits =========
	limits, succes := wgpu.AdapterGetLimits(adapter)
	if succes != .Success {
		panic("get adapter limits failure")
	}
	fmt.println("adapter limits:")
	fmt.println("  maxBindingsPerBindGroup: ", limits.maxBindingsPerBindGroup)
	fmt.println("  maxDynamicUniformBuffersPerPipelineLayout: ", limits.maxDynamicUniformBuffersPerPipelineLayout)
	fmt.println("  maxDynamicStorageBuffersPerPipelineLayout: ", limits.maxDynamicStorageBuffersPerPipelineLayout)
	fmt.println("  maxSampledTexturesPerShaderStage: ", limits.maxSampledTexturesPerShaderStage)
	fmt.println("  maxSamplersPerShaderStage: ", limits.maxSamplersPerShaderStage)
	fmt.println("  maxStorageBuffersPerShaderStage: ", limits.maxStorageBuffersPerShaderStage)
	fmt.println("  maxStorageTexturesPerShaderStage: ", limits.maxStorageTexturesPerShaderStage)
	fmt.println("  maxUniformBuffersPerShaderStage: ", limits.maxUniformBuffersPerShaderStage)
	fmt.println("  maxUniformBufferBindingSize: ", limits.maxUniformBufferBindingSize)
	fmt.println("  maxStorageBufferBindingSize: ", limits.maxStorageBufferBindingSize)
	fmt.println("  minUniformBufferOffsetAlignment: ", limits.minUniformBufferOffsetAlignment)
	
	// ========= adapter features =========
	features := wgpu.AdapterGetFeatures(adapter)
	fmt.println("adapter features:")
	for i : uint = 0; i < features.featureCount; i += 1 {
		fmt.println("  feature ", i, ": ", features.features[i])
	}
	
	// ========= adapter properties =========
	info, status := wgpu.AdapterGetInfo(adapter)
	fmt.println("adapter properties")
	fmt.println("  vendor name: ", info.vendor)
	fmt.println("  device name: ", info.device)
	fmt.println("  architecture name: ", info.architecture)
	fmt.println("  description: ", info.description)
	fmt.println("  backend type: ", info.backendType)
	fmt.println("  adapter type: ", info.adapterType)
	fmt.println("  device id: ", info.deviceID)
	fmt.println("  vendor id: ", info.vendorID)
}