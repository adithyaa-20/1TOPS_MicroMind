class c_1700569_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700569_6;
    c_1700569_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1zz01x0zx1z10100xx01000x00z010zxzxxxzxzxxzxxxxzxzxzxzzzxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
