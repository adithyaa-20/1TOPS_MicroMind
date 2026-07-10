class c_1703365_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703365_6;
    c_1703365_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z110x0xzx1xz010xzz01111x0z010x0zzxxxxxzxzzzzxxxxzzzxxxzzzzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
