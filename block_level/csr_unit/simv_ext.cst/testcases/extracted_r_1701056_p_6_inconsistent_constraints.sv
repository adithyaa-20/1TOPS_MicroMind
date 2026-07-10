class c_1701056_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701056_6;
    c_1701056_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x11zx0z011zzzzzx00z101zzz0zxx1zzzxzxzzzzxzxzzzzxzxxzxzxxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
