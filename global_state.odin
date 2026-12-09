package engine

import "base:runtime"
import "core:fmt"
import "vendor:glfw"
import "vendor:wgpu"
import "vendor:wgpu/glfwglue"

state: struct {
	ctx:      runtime.Context,
	window:   glfw.WindowHandle,
	surface:  wgpu.Surface,
	adapter:  wgpu.Adapter,
	device:   wgpu.Device,
	queue:    wgpu.Queue,
	pipeline: wgpu.RenderPipeline,
	commands: [dynamic]wgpu.CommandBuffer,
}

initialize_state :: proc() {
	state.ctx = context

	// ========= glfw =========
	if !glfw.Init() {
		panic("[glfw] init failure")
	}

	glfw.WindowHint(glfw.CLIENT_API, glfw.NO_API)
	glfw.WindowHint(glfw.RESIZABLE, glfw.FALSE)
	state.window = glfw.CreateWindow(960, 540, "WGPU Native Triangle", nil, nil)
	if state.window == nil {
		panic("Could not open window!")
	}

	// ========= create instance =========
	desc: wgpu.InstanceDescriptor
	desc.nextInChain = nil
	instance := wgpu.CreateInstance(&desc)
	if instance == nil {
		panic("WebGPU is not supported")
	}
	fmt.println("WebGPU is supported")

	state.surface = glfwglue.GetSurface(instance, state.window)

	state.adapter = request_adapter(instance, state.surface)
	wgpu.InstanceRelease(instance)
	fmt.println("Got the state.adapter")

	//print_adapter_info(state.adapter)

	// ========= state.surface capabilities =========
	surface_capabilities, status := wgpu.SurfaceGetCapabilities(state.surface, state.adapter)
	if status != .Success {
		panic("could not get state.surface capabilities")
	}

	// ========= request device =========
	state.device = request_device(state.adapter)
	fmt.println("Got the device")
	//print_device_info(device)

	// ========= queue =========
	state.queue = wgpu.DeviceGetQueue(state.device)
	queue_info(state.queue)
	//command_encoder(device, queue)

	fmt.println("queue made")

	// ========= state.surface configuration =========
	surface_config: wgpu.SurfaceConfiguration
	surface_config.nextInChain = nil
	surface_config.width = 960
	surface_config.height = 540
	surface_config.usage = {.RenderAttachment}
	surface_config.format = surface_capabilities.formats[0]
	surface_config.viewFormatCount = 0
	surface_config.viewFormats = nil
	surface_config.device = state.device
	surface_config.presentMode = .Fifo
	surface_config.alphaMode = .Auto

	wgpu.SurfaceConfigure(state.surface, &surface_config)

	fmt.println("state.surface configured")

	state.pipeline = InitializePipeline(state.device, surface_capabilities.formats[0])
	fmt.println("pipeline initilize")
}

finalize_state :: proc() {
	glfw.Terminate()
	glfw.DestroyWindow(state.window)
	wgpu.SurfaceRelease(state.surface)
	wgpu.AdapterRelease(state.adapter)
	wgpu.DeviceRelease(state.device)
	wgpu.QueueRelease(state.queue)
	wgpu.RenderPipelineRelease(state.pipeline)
}
