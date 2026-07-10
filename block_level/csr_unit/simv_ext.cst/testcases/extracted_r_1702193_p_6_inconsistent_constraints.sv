class c_1702193_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702193_6;
    c_1702193_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz000xxxz1xxxz01zz0010z10xx0xx0xxzxzxzxxxzxxxxxxxzxzxzzzxzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
