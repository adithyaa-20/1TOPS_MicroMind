class c_1703692_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703692_6;
    c_1703692_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0xz0x0x1z0zx0z1zx0z110zz0zzx0xzzxzzzxzzxzxxzxzxxzxxzzxzxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
