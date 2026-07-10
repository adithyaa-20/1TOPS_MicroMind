class c_1705058_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705058_6;
    c_1705058_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101zx1zzx11zxx0z10x1z100zx100110xzxzzxzzzzzxxzzxxxzzzxzxzzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
