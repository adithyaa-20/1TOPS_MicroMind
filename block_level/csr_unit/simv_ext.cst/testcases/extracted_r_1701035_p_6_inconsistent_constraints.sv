class c_1701035_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701035_6;
    c_1701035_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzxx1zz1x111xxz1000x1111xxxx11zzzxzxzxzxzxxxxzzxxzxxzzzzxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
