class c_1704439_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704439_6;
    c_1704439_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101z0z1z1xzzx0z0zz111xz0xxzzzzxzzzxzzxzzxxzzzxxzzzzxxzxxzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
