package engine

import "core:fmt"
import "vendor:glfw"
import "vendor:wgpu"
import "vendor:wgpu/glfwglue"

main :: proc() {
	initialize_state()
	defer finalize_state()

	for !glfw.WindowShouldClose(state.window) {
		glfw.PollEvents()

		// ========= state.surface texture =========
		surface_texture, target_view := get_next_surface_data(state.surface)
		if target_view == nil {
			break
		}
		defer wgpu.TextureRelease(surface_texture.texture)

		// ========= commands encoder =========
		encoder_desc: wgpu.CommandEncoderDescriptor
		encoder_desc.nextInChain = nil
		encoder_desc.label = "my command encoder"

		encoder := wgpu.DeviceCreateCommandEncoder(state.device, &encoder_desc)
		wgpu.CommandEncoderInsertDebugMarker(encoder, "do one thing")
		wgpu.CommandEncoderInsertDebugMarker(encoder, "do another thing")

		//fmt.println("command encoder configured")
		
		create_buffer(state.device, state.queue)

		// ========= render pass color attachment =========
		render_pass_color_attachment: wgpu.RenderPassColorAttachment
		render_pass_color_attachment.view = target_view
		render_pass_color_attachment.resolveTarget = nil
		render_pass_color_attachment.loadOp = .Clear
		render_pass_color_attachment.storeOp = .Store
		render_pass_color_attachment.clearValue = {0.9, 0.1, 0.2, 1}
		render_pass_color_attachment.depthSlice = wgpu.DEPTH_SLICE_UNDEFINED

		// ========= render pass descriptor =========
		render_pass_desc: wgpu.RenderPassDescriptor
		render_pass_desc.nextInChain = nil
		render_pass_desc.colorAttachmentCount = 1
		render_pass_desc.colorAttachments = &render_pass_color_attachment
		render_pass_desc.depthStencilAttachment = nil
		render_pass_desc.timestampWrites = nil

		// ========= render pass encoder =========
		render_pass := wgpu.CommandEncoderBeginRenderPass(encoder, &render_pass_desc)

		wgpu.RenderPassEncoderSetPipeline(render_pass, state.pipeline)
		wgpu.RenderPassEncoderDraw(render_pass, 3, 1, 0, 0)

		wgpu.RenderPassEncoderEnd(render_pass)
		wgpu.RenderPassEncoderRelease(render_pass)

		//fmt.println("render pass encoder configured")

		buffer_desc: wgpu.CommandBufferDescriptor
		buffer_desc.nextInChain = nil
		buffer_desc.label = "my command encoder"
		command := wgpu.CommandEncoderFinish(encoder, &buffer_desc)
		append(&state.commands, command)
		defer pop(&state.commands)
		wgpu.CommandEncoderRelease(encoder)

		//fmt.println("submitting commands...")
		wgpu.QueueSubmit(state.queue, state.commands[:])
		for command in state.commands {
			wgpu.CommandBufferRelease(command)
		}
		//fmt.println("commands submitted.")

		wgpu.TextureViewRelease(target_view)
		wgpu.SurfacePresent(state.surface)
		wgpu.DevicePoll(state.device, false)
	}
}
