class c_1700403_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700403_6;
    c_1700403_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1x10110z0x0101zzzz1100zzx1x100zzzzzzxzzxzzzxzxzzzxzxxzzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
