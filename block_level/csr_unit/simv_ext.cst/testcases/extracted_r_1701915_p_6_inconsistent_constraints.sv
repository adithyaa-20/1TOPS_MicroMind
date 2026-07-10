class c_1701915_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701915_6;
    c_1701915_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zx00x1z1xxx01z0zzxx00101z0zzz1xxzxxxxzxzzzxzxxzxzxxxzxzxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
