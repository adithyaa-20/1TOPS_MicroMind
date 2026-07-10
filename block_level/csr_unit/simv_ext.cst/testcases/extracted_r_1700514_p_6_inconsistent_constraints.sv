class c_1700514_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700514_6;
    c_1700514_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00z001xz0xz00xx0xz0zzzxxz00xzzxxzzzxzxxzzxxzxxxzxxxzzxxzxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
