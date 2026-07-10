class c_1704793_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704793_6;
    c_1704793_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1xz0x0x1z000xz00xxzx1zzxzx1zzzzzzzzxzxzxxxxxzzxxxxzzxzxxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
