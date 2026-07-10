class c_1701994_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701994_6;
    c_1701994_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0zxz11110z1z0z1z11z1z00z0zx101xxxzzzxzzxxxzzxxxzxzxxzxzzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
