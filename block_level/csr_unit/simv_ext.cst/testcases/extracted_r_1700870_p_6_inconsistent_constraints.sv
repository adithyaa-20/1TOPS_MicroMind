class c_1700870_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700870_6;
    c_1700870_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111xzx0x010zz00z11z0xx1xz1z0z1x1xzxzxxzxxxxzzxzxzzzxzzzzzzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
