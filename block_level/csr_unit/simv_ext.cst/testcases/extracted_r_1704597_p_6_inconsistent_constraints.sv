class c_1704597_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704597_6;
    c_1704597_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z0xx0z1xxx0zxzz1xxxz00x111011zxzxzzxzzxzzxxxzxxzzxzxxzxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
