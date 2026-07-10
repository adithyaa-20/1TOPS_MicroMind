class c_1704865_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704865_6;
    c_1704865_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzx1z0xx11xz1xx1x0111xxxzx0z10xzxxzzzxzxxxzxxzxzxxzzxxxxzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
