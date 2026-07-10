class c_1701809_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701809_6;
    c_1701809_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x001zz011x0x01zz00100zxxx10z000xxxxzxzxzxxzzzzxxzzzxxzxxzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
