class c_1702164_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702164_6;
    c_1702164_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1xzzzxx100xz111z0z011zzx0x00z1xzxxxzxzxxzzzzzxzzxzxzxzxzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
