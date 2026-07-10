class c_1701174_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701174_6;
    c_1701174_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0zx0zx01xxxz1z011zxx1xx0x011z1xzzxzzzzzxzxzxzxzzxxzzxzxxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
