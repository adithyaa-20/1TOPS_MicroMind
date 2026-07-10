class c_1703741_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703741_6;
    c_1703741_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0x1z10zxzx11x0z0zxxx11x1z010z0zzxxxxxzzxxzxxxzxxxxxzzxzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
