class c_1703367_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703367_6;
    c_1703367_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx010zxzz011xz1xz0x01xx10z111zxzzxxxxzxxzxzxxxxzxzxxxxzxzxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
