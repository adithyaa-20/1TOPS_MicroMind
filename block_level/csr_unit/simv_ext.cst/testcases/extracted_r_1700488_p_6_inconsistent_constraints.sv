class c_1700488_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700488_6;
    c_1700488_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz11zxx00z1x0100x1z1xxz0xz010zzxxzxxxzxxzxxxzzxzzxxzzxxzxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
