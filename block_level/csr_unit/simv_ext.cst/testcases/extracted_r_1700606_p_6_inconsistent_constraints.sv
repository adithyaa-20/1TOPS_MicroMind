class c_1700606_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700606_6;
    c_1700606_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx1z1zzzxx10xzxx0000z0zxz0xz00xxzzzzzzzzxzzxzxzzzxxzzzzxxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
