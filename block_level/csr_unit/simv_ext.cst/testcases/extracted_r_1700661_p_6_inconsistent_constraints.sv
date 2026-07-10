class c_1700661_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700661_6;
    c_1700661_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1zx010z1z11zz1zx0010x0zz0z0zxzxxxxxzxzxzzxxxxzzzxxxxxzxzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
