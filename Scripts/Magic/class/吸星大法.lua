-- Kình Hấp (Hấp Thụ Lớn)
local tbTable = GameMain:GetMod("MagicHelper");
local tbMagic = tbTable:GetMagic("Hấp Tinh Đại Pháp"); -- Tên phép thuật/công pháp

function tbMagic:Init()
end

function tbMagic:TargetCheck(k, t)	
	-- Kiểm tra tính hợp lệ của mục tiêu
	local npc = t;
	if npc.IsPuppet or npc.IsZombie or npc.IsDeath  then
		-- Không thể dùng lên Con rối, Xác sống, hoặc đối tượng đã chết
		return false;
	end
	return true;
end

function tbMagic:MagicEnter(IDs, IsThing)
	-- Ghi lại ID của mục tiêu để theo dõi trong quá trình thi triển
	self.TargetID = IDs[0];
end

function tbMagic:MagicStep(dt, duration)-- Giá trị trả về: 0 tiếp tục, 1 thành công và kết thúc, -1 thất bại và kết thúc
	-- Cập nhật thanh tiến trình (dựa trên thời gian thi triển chia cho Tham số 1)
	self:SetProgress(duration/self.magic.Param1);
	if duration >= self.magic.Param1 then	
		-- Hoàn thành thời gian yêu cầu, thi triển thành công
		return 1;	
	end
	return 0;
end

function tbMagic:MagicLeave(success)	
	-- Pháp thuật kết thúc
	if success == true then
		local target = ThingMgr:FindThingByID(self.TargetID)
		if target ~= nil then
			-- Tính toán lượng Linh lực hấp thụ
            if target.MaxLing > (self.bind.MaxLing - self.bind.LingV) then
                -- Nếu Linh lực tối đa của mục tiêu đủ để lấp đầy Linh lực còn thiếu của người thi triển
                self.bind:AddLing(self.bind.MaxLing - self.bind.LingV);
            else
                -- Nếu không đủ, hấp thụ toàn bộ Linh lực tối đa của mục tiêu
                self.bind:AddLing(target.MaxLing);
            end
            -- Mục tiêu mất toàn bộ Linh lực hiện tại
            target:AddLing(-target.LingV)
			-- Người thi triển nhận một hiệu ứng bổ trợ (modifier) được định nghĩa bởi Tham số chuỗi 1
			self.bind:AddModifier(self.magic.sParam1)
			-- Phát hiệu ứng hình ảnh
			WorldLua:PlayEffect("Effect/A/Prefabs/Projectiles/Fire/FireImpactNormal", target.Pos, 5);
            -- Mục tiêu bị tiêu hủy
            target:DestroySelf();
		end
	end	
end

function tbMagic:OnGetSaveData()
	-- Không lưu dữ liệu đặc biệt nào
	return nil;	
end

function tbMagic:OnLoadData(tbData,IDs, IsThing)	
	-- Tải lại ID mục tiêu
	self.TargetID = IDs[0]
end
