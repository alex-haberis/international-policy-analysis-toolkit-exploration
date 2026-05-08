function aMultSubMat = create_anticipated_shock_multiplier_sub_matrix(...
    aMultMat,H,nx,t)
aMultSubMat = nan(nx*(H-t+1),(H-t+1));
step1 = 0;
step2 = 0;
for ix = 1:nx
    aMultSubMat((1+step1):(H-t+1+step1),:) = ...
        aMultMat((1+step2):(H-t+1+step2),1:(H-t+1));    
    step1 = ix*(H-t+1);
    step2 = ix*H;
end

end