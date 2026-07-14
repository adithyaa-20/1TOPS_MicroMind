class c_32_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_32_6;
    c_32_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzzz1zz0x1zz0x1xzx1zzz0zx1xx11xxzzxxxxxzzzzxzxxxxxzxzzxxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
