class c_1700454_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700454_6;
    c_1700454_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxx0110x1x10zx0z0011x10101x01zxzxxxxxxxzxxxzxxxzzzxxzzxxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
