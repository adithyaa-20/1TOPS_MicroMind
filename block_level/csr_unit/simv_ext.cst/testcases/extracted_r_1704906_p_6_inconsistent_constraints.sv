class c_1704906_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704906_6;
    c_1704906_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx011x0xz10zx1zz1zzx00x0z1z0zx0xxxzxzxzxxzzzzxxxxxxxxxzxzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
