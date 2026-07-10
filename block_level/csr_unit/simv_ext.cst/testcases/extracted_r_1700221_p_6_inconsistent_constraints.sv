class c_1700221_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700221_6;
    c_1700221_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zzx1zzzz1000z000x01100x11zxxz1zzxxzxzzxxzxzzxxzxzxzzxzxxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
