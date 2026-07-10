class c_1701226_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701226_6;
    c_1701226_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx10xz11z10x11zz1z10z0z1xz11xz0xzzzzxzxzxxxzxzzxzzxxxxxzxxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
