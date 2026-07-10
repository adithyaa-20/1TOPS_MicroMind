class c_1701804_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701804_6;
    c_1701804_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z1z1z1zx0xz1x010001x1zz0z1x1xzzxzzzxxzzxzxxzxzzzzzxzxzxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
