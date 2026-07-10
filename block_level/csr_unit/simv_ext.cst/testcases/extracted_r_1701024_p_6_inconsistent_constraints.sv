class c_1701024_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701024_6;
    c_1701024_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xx01xx11xx10z110001000101z001xxzzzzxzzzxxxxzxxzxzxxxzzzxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
