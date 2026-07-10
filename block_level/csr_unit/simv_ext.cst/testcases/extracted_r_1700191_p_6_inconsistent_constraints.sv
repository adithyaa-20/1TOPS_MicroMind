class c_1700191_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700191_6;
    c_1700191_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z11z1zzzzzz1zz00xxxz1z00xz100zzzxxzzzxzxxxxxxxxxzxxzxxxzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
