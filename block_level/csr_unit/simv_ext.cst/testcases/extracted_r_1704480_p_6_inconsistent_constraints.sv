class c_1704480_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704480_6;
    c_1704480_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1zz0z0001xx01x0x0xz1z1xzzx00z0zxxxzxzxxzzxxzxxxxxxzxzxzxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
