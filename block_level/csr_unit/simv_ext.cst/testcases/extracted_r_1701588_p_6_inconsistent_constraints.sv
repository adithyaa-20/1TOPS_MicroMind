class c_1701588_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701588_6;
    c_1701588_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1001zz0zxz10zzx01xxx0xx00zzx1z1zxxzxxzxzxzzxzxzzzxzxxzxzzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
