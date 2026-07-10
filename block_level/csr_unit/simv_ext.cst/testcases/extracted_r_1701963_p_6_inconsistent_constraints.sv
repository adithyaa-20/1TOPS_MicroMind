class c_1701963_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701963_6;
    c_1701963_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx011zxx1z1xx1zx0010xzzxx0z10xxxxzxzxzzxzzzxzzzzxxzxzxzxzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
