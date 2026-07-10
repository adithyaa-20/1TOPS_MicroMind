class c_1703274_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703274_6;
    c_1703274_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z111x1z1xxz10zz1010x11x010xzz0xzzxxzxzxzxxzzzxzzzzzzxzzzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
