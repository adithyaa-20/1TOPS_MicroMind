class c_1703714_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703714_6;
    c_1703714_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzzxzxxxz01110x0z00z1xzxz1100xzzzzxzxzzzxzzzxxxzzxzxxxxzzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
