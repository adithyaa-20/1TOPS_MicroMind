class c_1701764_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701764_6;
    c_1701764_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z1xzzxxzx0x0x101x10xz0z1xx0z11xzzxzxxzzxxxzzzzzxzxxxzxzzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
