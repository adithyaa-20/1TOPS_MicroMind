class c_1701818_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701818_6;
    c_1701818_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z1xzzxz01x1x1xzxxz10z0z11xz0xxxzzxzzzxzzzxxzzxxxzzxzxzzxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
