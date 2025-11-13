-- Linh Tê Chú (Phép Thuật Cảm Ứng Tâm Linh)
local tbTable = GameMain:GetMod("MagicHelper");
local tbMagic = tbTable:GetMagic("Sinh Tử Phù"); -- Tên được sử dụng trong hệ thống game

function tbMagic:Init()
end

function tbMagic:TargetCheck(k, t)
	local tLuaHelper = t.LuaHelper
	-- Kiểm tra xem mục tiêu đã bị thi triển Linh Tê Chú (FALG_LINGXIZHOU) chưa
	if (t:CheckSpecialFlag(g_emNpcSpecailFlag.FALG_LINGXIZHOU) > 0) then
		self:SetCheckMsg(XT("Nhân vật này đã bị thi triển Tâm Ấn Quyết rồi, không thể dùng lại")) -- Dịch: "該角色已被釋放過心印訣，無法再次使用"
		return false
	end
	-- Kiểm tra phe
	if (t.Camp == g_emFightCamp.Player) then
		self:SetCheckMsg(XT("Không thể dùng lên nhân vật phe mình"))
		return false
	end
	-- Kiểm tra xem có còn tỉnh táo/ý thức không
	if (not t.IsAlive) then
		self:SetCheckMsg(XT("Nhân vật này đã mất đi linh trí"))
		return false
	end
	-- Kiểm tra trạng thái môn đồ (chỉ dành cho môn đồ)
	if (tLuaHelper:IsDisciple() and not t:CheckHealthState(g_emNpcHealthState.Coma)) then
		self:SetCheckMsg(XT("Nhân vật này chưa trong trạng thái hôn mê"))
		return false
	end
	
	return true;
end

function tbMagic:MagicEnter(IDs, IsThing)
	-- Lưu ID mục tiêu, tìm đối tượng và kiểm tra xem đó có phải là môn đồ (Disciple) không
	self.TargetID = IDs[0]
	self.target = ThingMgr:FindThingByID(self.TargetID)
	self.tLuaHelper = self.target.LuaHelper
	self.IsDisciple = self.tLuaHelper:IsDisciple()
end

function tbMagic:MagicStep(dt, duration)-- Giá trị trả về: 0 tiếp tục, 1 thành công và kết thúc, -1 thất bại và kết thúc		
	-- Nếu là đệ tử (nội môn), kiểm tra xem họ có còn hôn mê không (nếu tỉnh lại thì thất bại)
	if (self.IsDisciple and not self.target:CheckHealthState(g_emNpcHealthState.Coma)) then
		return -1 -- Nội môn cần phải hôn mê
	end

	self:SetProgress(duration/self.magic.Param1);
	if duration >= self.magic.Param1 then	
		return 1;	
	end
	return 0;
end

function tbMagic:MagicLeave(success)
	if success == true then
		local magicres = false
		if (self.IsDisciple) then
			-- Logic cho Đệ tử/Nội môn (có tính toán tỷ lệ thành công)
			local tLuaHelper = self.target.LuaHelper
			local LuaHelper = self.bind.LuaHelper;

			local tGLevel = tLuaHelper:GetGLevel() -- Cấp độ công pháp của mục tiêu
			local tPerception = tLuaHelper:GetPerception() -- Cảm ngộ/Nhận thức của mục tiêu
			local GLevel = LuaHelper:GetGLevel() -- Cấp độ công pháp của người thi triển
			local Perception = LuaHelper:GetPerception() -- Cảm ngộ/Nhận thức của người thi triển
			local daohang = LuaHelper:GetDaoHang(); -- Đạo Hạnh của người thi triển
			
			-- Tính tỷ lệ thành công dựa trên sự chênh lệch cấp độ công pháp, cảm ngộ và Đạo Hạnh
			local rate = (GLevel - tGLevel) * 0.3 + (Perception - tPerception) * 0.1 + daohang * 0.01
			magicres = world:CheckRate(rate) -- Kiểm tra tỷ lệ
--[[
			print("tGLevel is", tGLevel)
			print("tPerception is", tPerception)
			print("GLevel is", GLevel)
			print("Perception is", Perception)
			print("daohang is", daohang)
			print("Rate is",  rate)
			print("result is", magicres)
			magicres = true
--]]--
			-- Đặt cờ đặc biệt cho mục tiêu: Linh Tê Chú đã được thi triển
			self.target:SetSpecialFlag(g_emNpcSpecailFlag.FALG_LINGXIZHOU, 1)
		else
			-- Logic cho NPC không phải đệ tử (luôn thành công)
			magicres = true
		end

		if magicres then					
			-- Đặt phe của mục tiêu thành phe Người chơi
			self.tLuaHelper:SetCamp(g_emFightCamp.Player, false)
			-- Thêm công pháp cho mục tiêu (sau khi bị thu phục)
			self.tLuaHelper:AddGongBySense()
		end
	end

	-- Xóa tham chiếu để giải phóng bộ nhớ
	self.TargetID = nil
	self.target = nil
	self.IsDisciple = nil
	self.tLuaHelper = nil
end

function tbMagic:OnGetSaveData()
	-- Lưu trạng thái "Là Đệ tử"
	return {IsDisciple = self.IsDisciple};	
end

function tbMagic:OnLoadData(tbData,IDs, IsThing)	
	-- Tải lại dữ liệu khi tải game
	self.TargetID = IDs[0]
	self.target = CS.XiaWorld.ThingMgr.Instance:FindThingByID(self.TargetID)
	self.tLuaHelper = self.target.LuaHelper
	self.IsDisciple = tbData.IsDisciple
end
