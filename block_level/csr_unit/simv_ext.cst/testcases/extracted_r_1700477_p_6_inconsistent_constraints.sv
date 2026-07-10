class c_1700477_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700477_6;
    c_1700477_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1zz1z100zz10x10000z110xz0x00z0zxxxxzzzzxxxxxzxxxxxxxxxxxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
