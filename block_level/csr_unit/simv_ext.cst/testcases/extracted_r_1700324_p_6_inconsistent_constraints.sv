class c_1700324_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700324_6;
    c_1700324_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111zz0zxzxx01001z1xz1xx1xx1z0z1zxxzxxzzzxzxxzxzzzxzxzxxxzzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
