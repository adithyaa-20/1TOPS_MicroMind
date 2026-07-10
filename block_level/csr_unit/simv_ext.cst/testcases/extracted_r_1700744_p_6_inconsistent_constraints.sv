class c_1700744_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700744_6;
    c_1700744_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzxzz0xx11z1zx110z0x0z0xxzxz11xzzxxxzxxxxxxzxxxxzzxzxzzxzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
