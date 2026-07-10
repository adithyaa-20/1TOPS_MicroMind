class c_1703271_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703271_6;
    c_1703271_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x110zx0z01x1x0xx0xx0x1z00xxxz0zzxxzxzzzxxzxxzxzzxxxxxxzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
