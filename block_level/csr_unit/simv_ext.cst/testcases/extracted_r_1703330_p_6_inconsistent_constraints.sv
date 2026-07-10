class c_1703330_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703330_6;
    c_1703330_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1z11101z1z00100z00zzxzzxxxxx0xzxxxxxzzxxzzxxxxxzxxzxxxxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
