class c_1701428_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701428_6;
    c_1701428_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011zzz0zz011x1x1zx010zxx0z100010xxxxzzzxzxzxzxzzzzxxxxxxxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
