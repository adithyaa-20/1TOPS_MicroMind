class c_1702116_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702116_6;
    c_1702116_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z11z0x1101z11z11xz1x0zz01zxxz0xxzxzxzxxzxzxzxxzxxxxxxxxxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
