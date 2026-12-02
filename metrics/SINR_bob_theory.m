%sinr of bob in theory 
function theory_sinr_bob = SINR_bob_theory ( cfg , H, W , k, B  ) 
     H_k = H(k,:)' * H(k,:); 
     power_signal = real( trace(W(:,:,k) * H_k) ) ; 
     interference = 0 ; 
     for j = 1:cfg.K
          if j ~= k 
               interference = interference + real(trace(W(:,:,j) * H_k))  ; 
          end 
     end 
     theory_sinr_bob = power_signal / (interference + ( cfg.sigma_C2)  + mean( abs( H_k(k,:) * B ).^2 ))    ; 
end 






