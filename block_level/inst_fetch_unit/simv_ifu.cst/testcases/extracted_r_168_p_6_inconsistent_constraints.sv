class c_168_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_168_6;
    c_168_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xx0xxx1xxxxz011z0z0x1xx01xz0zxxxzzzzzzzxzzxzzxzzxxzxxxxxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
