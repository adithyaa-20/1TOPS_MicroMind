class c_1701937_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701937_6;
    c_1701937_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z010zzzxzxxx1z1010x0zx100z110x0zxzxzzzxzxxzxxzxzzzxzxzzzxzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
