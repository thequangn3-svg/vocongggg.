-- Kình Hấp (Hút Khí Kiểu Cá Voi)
local tbTable = GameMain:GetMod("MagicHelper");
local tbMagic = tbTable:GetMagic("Nghệ Thuật Thần Thánh Biển Bắc"); -- Dịch: North Sea Divine Art

function tbMagic:Init()
end

function tbMagic:TargetCheck(k, t)	
	-- Kiểm tra mục tiêu có hợp lệ hay không
	local npc = t;
	if npc.IsPuppet or npc.IsZombie or npc.IsDeath  then
		-- Con rối, Xác sống, hoặc đã chết thì không hợp lệ
		return false;
	end
	return true;
end

function tbMagic:MagicEnter(IDs, IsThing)
	-- Bắt đầu thi triển pháp thuật, lưu ID của mục tiêu đầu tiên
	self.TargetID = IDs[0];
end

function tbMagic:MagicStep(dt, duration)-- Giá trị trả về: 0 tiếp tục, 1 thành công và kết thúc, -1 thất bại và kết thúc
	-- Cập nhật thanh tiến trình
	self:SetProgress(duration/self.magic.Param1); 
	if duration >= self.magic.Param1 then	
		-- Nếu thời gian thi triển đạt đến tham số yêu cầu
		return 1;	
	end
	return 0;
end

function tbMagic:MagicLeave(success)	
	-- Pháp thuật kết thúc (thành công hoặc thất bại)
	if success == true then
		local target = ThingMgr:FindThingByID(self.TargetID)
		if target ~= nil then
			-- Nếu Linh lực tối đa của mục tiêu lớn hơn Linh lực còn thiếu của người thi triển (self.bind)
            if target.MaxLing > (self.bind.MaxLing - self.bind.LingV) then
                -- Người thi triển hấp thụ đủ phần Linh lực còn thiếu để đạt tối đa
                self.bind:AddLing(self.bind.MaxLing - self.bind.LingV);
            else
                -- Người thi triển hấp thụ toàn bộ Linh lực tối đa của mục tiêu
                self.bind:AddLing(target.MaxLing);
            end
            -- Mục tiêu mất toàn bộ Linh lực hiện tại
            target:AddLing(-target.LingV)
			-- Người thi triển nhận thêm một hiệu ứng bổ trợ (modifier)
			self.bind:AddModifier(self.magic.sParam1)
			-- Phát hiệu ứng hình ảnh
			WorldLua:PlayEffect("Effect/A/Prefabs/Projectiles/Fire/FireImpactNormal", target.Pos, 5);
			-- Mục tiêu bị tiêu hủy
            target:DestroySelf();
		end
	end	
end

function tbMagic:OnGetSaveData()
	-- Không lưu dữ liệu đặc biệt
	return nil;	
end

function tbMagic:OnLoadData(tbData,IDs, IsThing)	
	-- Tải lại ID mục tiêu khi tải game
	self.TargetID = IDs[0]
end
