class c_1703873_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703873_6;
    c_1703873_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0xxx0zx0zz1xz1011zz01xzzxxxx1zzzzzzzzxzxzxzzxzxxxzxzzzzzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
