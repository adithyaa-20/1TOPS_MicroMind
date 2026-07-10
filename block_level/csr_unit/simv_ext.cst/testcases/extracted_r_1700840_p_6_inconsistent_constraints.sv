class c_1700840_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700840_6;
    c_1700840_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11xzzz1xxx1z1x0z0z10x0xz1x11z0zxzzzxxxxzzxxxxzzzxxxxxzxxxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
